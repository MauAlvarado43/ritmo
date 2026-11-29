// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $WorkoutSessionsTable extends WorkoutSessions
    with TableInfo<$WorkoutSessionsTable, WorkoutSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMsMeta = const VerificationMeta(
    'startedAtMs',
  );
  @override
  late final GeneratedColumn<int> startedAtMs = GeneratedColumn<int>(
    'started_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedOffsetMinutesMeta =
      const VerificationMeta('startedOffsetMinutes');
  @override
  late final GeneratedColumn<int> startedOffsetMinutes = GeneratedColumn<int>(
    'started_offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMsMeta = const VerificationMeta(
    'completedAtMs',
  );
  @override
  late final GeneratedColumn<int> completedAtMs = GeneratedColumn<int>(
    'completed_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originDeviceIdMeta = const VerificationMeta(
    'originDeviceId',
  );
  @override
  late final GeneratedColumn<String> originDeviceId = GeneratedColumn<String>(
    'origin_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _performedOnMeta = const VerificationMeta(
    'performedOn',
  );
  @override
  late final GeneratedColumn<String> performedOn = GeneratedColumn<String>(
    'performed_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _focusMeta = const VerificationMeta('focus');
  @override
  late final GeneratedColumn<String> focus = GeneratedColumn<String>(
    'focus',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('General'),
  );
  static const VerificationMeta _elapsedMsMeta = const VerificationMeta(
    'elapsedMs',
  );
  @override
  late final GeneratedColumn<int> elapsedMs = GeneratedColumn<int>(
    'elapsed_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _timerStartedAtMsMeta = const VerificationMeta(
    'timerStartedAtMs',
  );
  @override
  late final GeneratedColumn<int> timerStartedAtMs = GeneratedColumn<int>(
    'timer_started_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    status,
    startedAtMs,
    startedOffsetMinutes,
    completedAtMs,
    createdAtMs,
    updatedAtMs,
    revision,
    originDeviceId,
    performedOn,
    focus,
    elapsedMs,
    timerStartedAtMs,
    deletedAtMs,
    routineId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('started_at_ms')) {
      context.handle(
        _startedAtMsMeta,
        startedAtMs.isAcceptableOrUnknown(
          data['started_at_ms']!,
          _startedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startedAtMsMeta);
    }
    if (data.containsKey('started_offset_minutes')) {
      context.handle(
        _startedOffsetMinutesMeta,
        startedOffsetMinutes.isAcceptableOrUnknown(
          data['started_offset_minutes']!,
          _startedOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startedOffsetMinutesMeta);
    }
    if (data.containsKey('completed_at_ms')) {
      context.handle(
        _completedAtMsMeta,
        completedAtMs.isAcceptableOrUnknown(
          data['completed_at_ms']!,
          _completedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('origin_device_id')) {
      context.handle(
        _originDeviceIdMeta,
        originDeviceId.isAcceptableOrUnknown(
          data['origin_device_id']!,
          _originDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originDeviceIdMeta);
    }
    if (data.containsKey('performed_on')) {
      context.handle(
        _performedOnMeta,
        performedOn.isAcceptableOrUnknown(
          data['performed_on']!,
          _performedOnMeta,
        ),
      );
    }
    if (data.containsKey('focus')) {
      context.handle(
        _focusMeta,
        focus.isAcceptableOrUnknown(data['focus']!, _focusMeta),
      );
    }
    if (data.containsKey('elapsed_ms')) {
      context.handle(
        _elapsedMsMeta,
        elapsedMs.isAcceptableOrUnknown(data['elapsed_ms']!, _elapsedMsMeta),
      );
    }
    if (data.containsKey('timer_started_at_ms')) {
      context.handle(
        _timerStartedAtMsMeta,
        timerStartedAtMs.isAcceptableOrUnknown(
          data['timer_started_at_ms']!,
          _timerStartedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      startedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at_ms'],
      )!,
      startedOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_offset_minutes'],
      )!,
      completedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at_ms'],
      ),
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      originDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_device_id'],
      )!,
      performedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}performed_on'],
      )!,
      focus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}focus'],
      )!,
      elapsedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_ms'],
      )!,
      timerStartedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timer_started_at_ms'],
      ),
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      ),
    );
  }

  @override
  $WorkoutSessionsTable createAlias(String alias) {
    return $WorkoutSessionsTable(attachedDatabase, alias);
  }
}

class WorkoutSession extends DataClass implements Insertable<WorkoutSession> {
  final String id;
  final String title;
  final String status;
  final int startedAtMs;
  final int startedOffsetMinutes;
  final int? completedAtMs;
  final int createdAtMs;
  final int updatedAtMs;
  final int revision;
  final String originDeviceId;
  final String performedOn;
  final String focus;
  final int elapsedMs;
  final int? timerStartedAtMs;
  final int? deletedAtMs;
  final String? routineId;
  const WorkoutSession({
    required this.id,
    required this.title,
    required this.status,
    required this.startedAtMs,
    required this.startedOffsetMinutes,
    this.completedAtMs,
    required this.createdAtMs,
    required this.updatedAtMs,
    required this.revision,
    required this.originDeviceId,
    required this.performedOn,
    required this.focus,
    required this.elapsedMs,
    this.timerStartedAtMs,
    this.deletedAtMs,
    this.routineId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['status'] = Variable<String>(status);
    map['started_at_ms'] = Variable<int>(startedAtMs);
    map['started_offset_minutes'] = Variable<int>(startedOffsetMinutes);
    if (!nullToAbsent || completedAtMs != null) {
      map['completed_at_ms'] = Variable<int>(completedAtMs);
    }
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    map['revision'] = Variable<int>(revision);
    map['origin_device_id'] = Variable<String>(originDeviceId);
    map['performed_on'] = Variable<String>(performedOn);
    map['focus'] = Variable<String>(focus);
    map['elapsed_ms'] = Variable<int>(elapsedMs);
    if (!nullToAbsent || timerStartedAtMs != null) {
      map['timer_started_at_ms'] = Variable<int>(timerStartedAtMs);
    }
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    if (!nullToAbsent || routineId != null) {
      map['routine_id'] = Variable<String>(routineId);
    }
    return map;
  }

  WorkoutSessionsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSessionsCompanion(
      id: Value(id),
      title: Value(title),
      status: Value(status),
      startedAtMs: Value(startedAtMs),
      startedOffsetMinutes: Value(startedOffsetMinutes),
      completedAtMs: completedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAtMs),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
      revision: Value(revision),
      originDeviceId: Value(originDeviceId),
      performedOn: Value(performedOn),
      focus: Value(focus),
      elapsedMs: Value(elapsedMs),
      timerStartedAtMs: timerStartedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(timerStartedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      routineId: routineId == null && nullToAbsent
          ? const Value.absent()
          : Value(routineId),
    );
  }

  factory WorkoutSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSession(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      status: serializer.fromJson<String>(json['status']),
      startedAtMs: serializer.fromJson<int>(json['startedAtMs']),
      startedOffsetMinutes: serializer.fromJson<int>(
        json['startedOffsetMinutes'],
      ),
      completedAtMs: serializer.fromJson<int?>(json['completedAtMs']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      revision: serializer.fromJson<int>(json['revision']),
      originDeviceId: serializer.fromJson<String>(json['originDeviceId']),
      performedOn: serializer.fromJson<String>(json['performedOn']),
      focus: serializer.fromJson<String>(json['focus']),
      elapsedMs: serializer.fromJson<int>(json['elapsedMs']),
      timerStartedAtMs: serializer.fromJson<int?>(json['timerStartedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      routineId: serializer.fromJson<String?>(json['routineId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'status': serializer.toJson<String>(status),
      'startedAtMs': serializer.toJson<int>(startedAtMs),
      'startedOffsetMinutes': serializer.toJson<int>(startedOffsetMinutes),
      'completedAtMs': serializer.toJson<int?>(completedAtMs),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'revision': serializer.toJson<int>(revision),
      'originDeviceId': serializer.toJson<String>(originDeviceId),
      'performedOn': serializer.toJson<String>(performedOn),
      'focus': serializer.toJson<String>(focus),
      'elapsedMs': serializer.toJson<int>(elapsedMs),
      'timerStartedAtMs': serializer.toJson<int?>(timerStartedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'routineId': serializer.toJson<String?>(routineId),
    };
  }

  WorkoutSession copyWith({
    String? id,
    String? title,
    String? status,
    int? startedAtMs,
    int? startedOffsetMinutes,
    Value<int?> completedAtMs = const Value.absent(),
    int? createdAtMs,
    int? updatedAtMs,
    int? revision,
    String? originDeviceId,
    String? performedOn,
    String? focus,
    int? elapsedMs,
    Value<int?> timerStartedAtMs = const Value.absent(),
    Value<int?> deletedAtMs = const Value.absent(),
    Value<String?> routineId = const Value.absent(),
  }) => WorkoutSession(
    id: id ?? this.id,
    title: title ?? this.title,
    status: status ?? this.status,
    startedAtMs: startedAtMs ?? this.startedAtMs,
    startedOffsetMinutes: startedOffsetMinutes ?? this.startedOffsetMinutes,
    completedAtMs: completedAtMs.present
        ? completedAtMs.value
        : this.completedAtMs,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    revision: revision ?? this.revision,
    originDeviceId: originDeviceId ?? this.originDeviceId,
    performedOn: performedOn ?? this.performedOn,
    focus: focus ?? this.focus,
    elapsedMs: elapsedMs ?? this.elapsedMs,
    timerStartedAtMs: timerStartedAtMs.present
        ? timerStartedAtMs.value
        : this.timerStartedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    routineId: routineId.present ? routineId.value : this.routineId,
  );
  WorkoutSession copyWithCompanion(WorkoutSessionsCompanion data) {
    return WorkoutSession(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      status: data.status.present ? data.status.value : this.status,
      startedAtMs: data.startedAtMs.present
          ? data.startedAtMs.value
          : this.startedAtMs,
      startedOffsetMinutes: data.startedOffsetMinutes.present
          ? data.startedOffsetMinutes.value
          : this.startedOffsetMinutes,
      completedAtMs: data.completedAtMs.present
          ? data.completedAtMs.value
          : this.completedAtMs,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      revision: data.revision.present ? data.revision.value : this.revision,
      originDeviceId: data.originDeviceId.present
          ? data.originDeviceId.value
          : this.originDeviceId,
      performedOn: data.performedOn.present
          ? data.performedOn.value
          : this.performedOn,
      focus: data.focus.present ? data.focus.value : this.focus,
      elapsedMs: data.elapsedMs.present ? data.elapsedMs.value : this.elapsedMs,
      timerStartedAtMs: data.timerStartedAtMs.present
          ? data.timerStartedAtMs.value
          : this.timerStartedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSession(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('status: $status, ')
          ..write('startedAtMs: $startedAtMs, ')
          ..write('startedOffsetMinutes: $startedOffsetMinutes, ')
          ..write('completedAtMs: $completedAtMs, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('revision: $revision, ')
          ..write('originDeviceId: $originDeviceId, ')
          ..write('performedOn: $performedOn, ')
          ..write('focus: $focus, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('timerStartedAtMs: $timerStartedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('routineId: $routineId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    status,
    startedAtMs,
    startedOffsetMinutes,
    completedAtMs,
    createdAtMs,
    updatedAtMs,
    revision,
    originDeviceId,
    performedOn,
    focus,
    elapsedMs,
    timerStartedAtMs,
    deletedAtMs,
    routineId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSession &&
          other.id == this.id &&
          other.title == this.title &&
          other.status == this.status &&
          other.startedAtMs == this.startedAtMs &&
          other.startedOffsetMinutes == this.startedOffsetMinutes &&
          other.completedAtMs == this.completedAtMs &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs &&
          other.revision == this.revision &&
          other.originDeviceId == this.originDeviceId &&
          other.performedOn == this.performedOn &&
          other.focus == this.focus &&
          other.elapsedMs == this.elapsedMs &&
          other.timerStartedAtMs == this.timerStartedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.routineId == this.routineId);
}

class WorkoutSessionsCompanion extends UpdateCompanion<WorkoutSession> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> status;
  final Value<int> startedAtMs;
  final Value<int> startedOffsetMinutes;
  final Value<int?> completedAtMs;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int> revision;
  final Value<String> originDeviceId;
  final Value<String> performedOn;
  final Value<String> focus;
  final Value<int> elapsedMs;
  final Value<int?> timerStartedAtMs;
  final Value<int?> deletedAtMs;
  final Value<String?> routineId;
  final Value<int> rowid;
  const WorkoutSessionsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.status = const Value.absent(),
    this.startedAtMs = const Value.absent(),
    this.startedOffsetMinutes = const Value.absent(),
    this.completedAtMs = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.revision = const Value.absent(),
    this.originDeviceId = const Value.absent(),
    this.performedOn = const Value.absent(),
    this.focus = const Value.absent(),
    this.elapsedMs = const Value.absent(),
    this.timerStartedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.routineId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutSessionsCompanion.insert({
    required String id,
    required String title,
    required String status,
    required int startedAtMs,
    required int startedOffsetMinutes,
    this.completedAtMs = const Value.absent(),
    required int createdAtMs,
    required int updatedAtMs,
    required int revision,
    required String originDeviceId,
    this.performedOn = const Value.absent(),
    this.focus = const Value.absent(),
    this.elapsedMs = const Value.absent(),
    this.timerStartedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.routineId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       status = Value(status),
       startedAtMs = Value(startedAtMs),
       startedOffsetMinutes = Value(startedOffsetMinutes),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs),
       revision = Value(revision),
       originDeviceId = Value(originDeviceId);
  static Insertable<WorkoutSession> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? status,
    Expression<int>? startedAtMs,
    Expression<int>? startedOffsetMinutes,
    Expression<int>? completedAtMs,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? revision,
    Expression<String>? originDeviceId,
    Expression<String>? performedOn,
    Expression<String>? focus,
    Expression<int>? elapsedMs,
    Expression<int>? timerStartedAtMs,
    Expression<int>? deletedAtMs,
    Expression<String>? routineId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (status != null) 'status': status,
      if (startedAtMs != null) 'started_at_ms': startedAtMs,
      if (startedOffsetMinutes != null)
        'started_offset_minutes': startedOffsetMinutes,
      if (completedAtMs != null) 'completed_at_ms': completedAtMs,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (revision != null) 'revision': revision,
      if (originDeviceId != null) 'origin_device_id': originDeviceId,
      if (performedOn != null) 'performed_on': performedOn,
      if (focus != null) 'focus': focus,
      if (elapsedMs != null) 'elapsed_ms': elapsedMs,
      if (timerStartedAtMs != null) 'timer_started_at_ms': timerStartedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (routineId != null) 'routine_id': routineId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? status,
    Value<int>? startedAtMs,
    Value<int>? startedOffsetMinutes,
    Value<int?>? completedAtMs,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int>? revision,
    Value<String>? originDeviceId,
    Value<String>? performedOn,
    Value<String>? focus,
    Value<int>? elapsedMs,
    Value<int?>? timerStartedAtMs,
    Value<int?>? deletedAtMs,
    Value<String?>? routineId,
    Value<int>? rowid,
  }) {
    return WorkoutSessionsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      status: status ?? this.status,
      startedAtMs: startedAtMs ?? this.startedAtMs,
      startedOffsetMinutes: startedOffsetMinutes ?? this.startedOffsetMinutes,
      completedAtMs: completedAtMs ?? this.completedAtMs,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      revision: revision ?? this.revision,
      originDeviceId: originDeviceId ?? this.originDeviceId,
      performedOn: performedOn ?? this.performedOn,
      focus: focus ?? this.focus,
      elapsedMs: elapsedMs ?? this.elapsedMs,
      timerStartedAtMs: timerStartedAtMs ?? this.timerStartedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      routineId: routineId ?? this.routineId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (startedAtMs.present) {
      map['started_at_ms'] = Variable<int>(startedAtMs.value);
    }
    if (startedOffsetMinutes.present) {
      map['started_offset_minutes'] = Variable<int>(startedOffsetMinutes.value);
    }
    if (completedAtMs.present) {
      map['completed_at_ms'] = Variable<int>(completedAtMs.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (originDeviceId.present) {
      map['origin_device_id'] = Variable<String>(originDeviceId.value);
    }
    if (performedOn.present) {
      map['performed_on'] = Variable<String>(performedOn.value);
    }
    if (focus.present) {
      map['focus'] = Variable<String>(focus.value);
    }
    if (elapsedMs.present) {
      map['elapsed_ms'] = Variable<int>(elapsedMs.value);
    }
    if (timerStartedAtMs.present) {
      map['timer_started_at_ms'] = Variable<int>(timerStartedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSessionsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('status: $status, ')
          ..write('startedAtMs: $startedAtMs, ')
          ..write('startedOffsetMinutes: $startedOffsetMinutes, ')
          ..write('completedAtMs: $completedAtMs, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('revision: $revision, ')
          ..write('originDeviceId: $originDeviceId, ')
          ..write('performedOn: $performedOn, ')
          ..write('focus: $focus, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('timerStartedAtMs: $timerStartedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('routineId: $routineId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExerciseCatalogTable extends ExerciseCatalog
    with TableInfo<$ExerciseCatalogTable, ExerciseCatalogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExerciseCatalogTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _muscleGroupMeta = const VerificationMeta(
    'muscleGroup',
  );
  @override
  late final GeneratedColumn<String> muscleGroup = GeneratedColumn<String>(
    'muscle_group',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, normalizedName, muscleGroup];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercise_catalog';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExerciseCatalogData> instance, {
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
    if (data.containsKey('muscle_group')) {
      context.handle(
        _muscleGroupMeta,
        muscleGroup.isAcceptableOrUnknown(
          data['muscle_group']!,
          _muscleGroupMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_muscleGroupMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExerciseCatalogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExerciseCatalogData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      normalizedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_name'],
      )!,
      muscleGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}muscle_group'],
      )!,
    );
  }

  @override
  $ExerciseCatalogTable createAlias(String alias) {
    return $ExerciseCatalogTable(attachedDatabase, alias);
  }
}

class ExerciseCatalogData extends DataClass
    implements Insertable<ExerciseCatalogData> {
  final String id;
  final String name;
  final String normalizedName;
  final String muscleGroup;
  const ExerciseCatalogData({
    required this.id,
    required this.name,
    required this.normalizedName,
    required this.muscleGroup,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['normalized_name'] = Variable<String>(normalizedName);
    map['muscle_group'] = Variable<String>(muscleGroup);
    return map;
  }

  ExerciseCatalogCompanion toCompanion(bool nullToAbsent) {
    return ExerciseCatalogCompanion(
      id: Value(id),
      name: Value(name),
      normalizedName: Value(normalizedName),
      muscleGroup: Value(muscleGroup),
    );
  }

  factory ExerciseCatalogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseCatalogData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      normalizedName: serializer.fromJson<String>(json['normalizedName']),
      muscleGroup: serializer.fromJson<String>(json['muscleGroup']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'normalizedName': serializer.toJson<String>(normalizedName),
      'muscleGroup': serializer.toJson<String>(muscleGroup),
    };
  }

  ExerciseCatalogData copyWith({
    String? id,
    String? name,
    String? normalizedName,
    String? muscleGroup,
  }) => ExerciseCatalogData(
    id: id ?? this.id,
    name: name ?? this.name,
    normalizedName: normalizedName ?? this.normalizedName,
    muscleGroup: muscleGroup ?? this.muscleGroup,
  );
  ExerciseCatalogData copyWithCompanion(ExerciseCatalogCompanion data) {
    return ExerciseCatalogData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      normalizedName: data.normalizedName.present
          ? data.normalizedName.value
          : this.normalizedName,
      muscleGroup: data.muscleGroup.present
          ? data.muscleGroup.value
          : this.muscleGroup,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseCatalogData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('muscleGroup: $muscleGroup')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, normalizedName, muscleGroup);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseCatalogData &&
          other.id == this.id &&
          other.name == this.name &&
          other.normalizedName == this.normalizedName &&
          other.muscleGroup == this.muscleGroup);
}

class ExerciseCatalogCompanion extends UpdateCompanion<ExerciseCatalogData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> normalizedName;
  final Value<String> muscleGroup;
  final Value<int> rowid;
  const ExerciseCatalogCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.normalizedName = const Value.absent(),
    this.muscleGroup = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExerciseCatalogCompanion.insert({
    required String id,
    required String name,
    required String normalizedName,
    required String muscleGroup,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       normalizedName = Value(normalizedName),
       muscleGroup = Value(muscleGroup);
  static Insertable<ExerciseCatalogData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? normalizedName,
    Expression<String>? muscleGroup,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (normalizedName != null) 'normalized_name': normalizedName,
      if (muscleGroup != null) 'muscle_group': muscleGroup,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExerciseCatalogCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? normalizedName,
    Value<String>? muscleGroup,
    Value<int>? rowid,
  }) {
    return ExerciseCatalogCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      normalizedName: normalizedName ?? this.normalizedName,
      muscleGroup: muscleGroup ?? this.muscleGroup,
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
    if (normalizedName.present) {
      map['normalized_name'] = Variable<String>(normalizedName.value);
    }
    if (muscleGroup.present) {
      map['muscle_group'] = Variable<String>(muscleGroup.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseCatalogCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('muscleGroup: $muscleGroup, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionExercisesTable extends SessionExercises
    with TableInfo<$SessionExercisesTable, SessionExercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_sessions (id)',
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
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _muscleGroupMeta = const VerificationMeta(
    'muscleGroup',
  );
  @override
  late final GeneratedColumn<String> muscleGroup = GeneratedColumn<String>(
    'muscle_group',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('General'),
  );
  static const VerificationMeta _catalogExerciseIdMeta = const VerificationMeta(
    'catalogExerciseId',
  );
  @override
  late final GeneratedColumn<String> catalogExerciseId =
      GeneratedColumn<String>(
        'catalog_exercise_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES exercise_catalog (id)',
        ),
      );
  static const VerificationMeta _targetSetsMeta = const VerificationMeta(
    'targetSets',
  );
  @override
  late final GeneratedColumn<int> targetSets = GeneratedColumn<int>(
    'target_sets',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetRepsMeta = const VerificationMeta(
    'targetReps',
  );
  @override
  late final GeneratedColumn<int> targetReps = GeneratedColumn<int>(
    'target_reps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultMilliLbMeta = const VerificationMeta(
    'defaultMilliLb',
  );
  @override
  late final GeneratedColumn<int> defaultMilliLb = GeneratedColumn<int>(
    'default_milli_lb',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    name,
    position,
    createdAtMs,
    muscleGroup,
    catalogExerciseId,
    targetSets,
    targetReps,
    defaultMilliLb,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionExercise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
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
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('muscle_group')) {
      context.handle(
        _muscleGroupMeta,
        muscleGroup.isAcceptableOrUnknown(
          data['muscle_group']!,
          _muscleGroupMeta,
        ),
      );
    }
    if (data.containsKey('catalog_exercise_id')) {
      context.handle(
        _catalogExerciseIdMeta,
        catalogExerciseId.isAcceptableOrUnknown(
          data['catalog_exercise_id']!,
          _catalogExerciseIdMeta,
        ),
      );
    }
    if (data.containsKey('target_sets')) {
      context.handle(
        _targetSetsMeta,
        targetSets.isAcceptableOrUnknown(data['target_sets']!, _targetSetsMeta),
      );
    }
    if (data.containsKey('target_reps')) {
      context.handle(
        _targetRepsMeta,
        targetReps.isAcceptableOrUnknown(data['target_reps']!, _targetRepsMeta),
      );
    }
    if (data.containsKey('default_milli_lb')) {
      context.handle(
        _defaultMilliLbMeta,
        defaultMilliLb.isAcceptableOrUnknown(
          data['default_milli_lb']!,
          _defaultMilliLbMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionExercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionExercise(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      muscleGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}muscle_group'],
      )!,
      catalogExerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catalog_exercise_id'],
      ),
      targetSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_sets'],
      ),
      targetReps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_reps'],
      ),
      defaultMilliLb: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_milli_lb'],
      ),
    );
  }

  @override
  $SessionExercisesTable createAlias(String alias) {
    return $SessionExercisesTable(attachedDatabase, alias);
  }
}

class SessionExercise extends DataClass implements Insertable<SessionExercise> {
  final String id;
  final String sessionId;
  final String name;
  final int position;
  final int createdAtMs;
  final String muscleGroup;
  final String? catalogExerciseId;
  final int? targetSets;
  final int? targetReps;
  final int? defaultMilliLb;
  const SessionExercise({
    required this.id,
    required this.sessionId,
    required this.name,
    required this.position,
    required this.createdAtMs,
    required this.muscleGroup,
    this.catalogExerciseId,
    this.targetSets,
    this.targetReps,
    this.defaultMilliLb,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['name'] = Variable<String>(name);
    map['position'] = Variable<int>(position);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['muscle_group'] = Variable<String>(muscleGroup);
    if (!nullToAbsent || catalogExerciseId != null) {
      map['catalog_exercise_id'] = Variable<String>(catalogExerciseId);
    }
    if (!nullToAbsent || targetSets != null) {
      map['target_sets'] = Variable<int>(targetSets);
    }
    if (!nullToAbsent || targetReps != null) {
      map['target_reps'] = Variable<int>(targetReps);
    }
    if (!nullToAbsent || defaultMilliLb != null) {
      map['default_milli_lb'] = Variable<int>(defaultMilliLb);
    }
    return map;
  }

  SessionExercisesCompanion toCompanion(bool nullToAbsent) {
    return SessionExercisesCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      name: Value(name),
      position: Value(position),
      createdAtMs: Value(createdAtMs),
      muscleGroup: Value(muscleGroup),
      catalogExerciseId: catalogExerciseId == null && nullToAbsent
          ? const Value.absent()
          : Value(catalogExerciseId),
      targetSets: targetSets == null && nullToAbsent
          ? const Value.absent()
          : Value(targetSets),
      targetReps: targetReps == null && nullToAbsent
          ? const Value.absent()
          : Value(targetReps),
      defaultMilliLb: defaultMilliLb == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultMilliLb),
    );
  }

  factory SessionExercise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionExercise(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      name: serializer.fromJson<String>(json['name']),
      position: serializer.fromJson<int>(json['position']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      muscleGroup: serializer.fromJson<String>(json['muscleGroup']),
      catalogExerciseId: serializer.fromJson<String?>(
        json['catalogExerciseId'],
      ),
      targetSets: serializer.fromJson<int?>(json['targetSets']),
      targetReps: serializer.fromJson<int?>(json['targetReps']),
      defaultMilliLb: serializer.fromJson<int?>(json['defaultMilliLb']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'name': serializer.toJson<String>(name),
      'position': serializer.toJson<int>(position),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'muscleGroup': serializer.toJson<String>(muscleGroup),
      'catalogExerciseId': serializer.toJson<String?>(catalogExerciseId),
      'targetSets': serializer.toJson<int?>(targetSets),
      'targetReps': serializer.toJson<int?>(targetReps),
      'defaultMilliLb': serializer.toJson<int?>(defaultMilliLb),
    };
  }

  SessionExercise copyWith({
    String? id,
    String? sessionId,
    String? name,
    int? position,
    int? createdAtMs,
    String? muscleGroup,
    Value<String?> catalogExerciseId = const Value.absent(),
    Value<int?> targetSets = const Value.absent(),
    Value<int?> targetReps = const Value.absent(),
    Value<int?> defaultMilliLb = const Value.absent(),
  }) => SessionExercise(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    name: name ?? this.name,
    position: position ?? this.position,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    muscleGroup: muscleGroup ?? this.muscleGroup,
    catalogExerciseId: catalogExerciseId.present
        ? catalogExerciseId.value
        : this.catalogExerciseId,
    targetSets: targetSets.present ? targetSets.value : this.targetSets,
    targetReps: targetReps.present ? targetReps.value : this.targetReps,
    defaultMilliLb: defaultMilliLb.present
        ? defaultMilliLb.value
        : this.defaultMilliLb,
  );
  SessionExercise copyWithCompanion(SessionExercisesCompanion data) {
    return SessionExercise(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      name: data.name.present ? data.name.value : this.name,
      position: data.position.present ? data.position.value : this.position,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      muscleGroup: data.muscleGroup.present
          ? data.muscleGroup.value
          : this.muscleGroup,
      catalogExerciseId: data.catalogExerciseId.present
          ? data.catalogExerciseId.value
          : this.catalogExerciseId,
      targetSets: data.targetSets.present
          ? data.targetSets.value
          : this.targetSets,
      targetReps: data.targetReps.present
          ? data.targetReps.value
          : this.targetReps,
      defaultMilliLb: data.defaultMilliLb.present
          ? data.defaultMilliLb.value
          : this.defaultMilliLb,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionExercise(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('muscleGroup: $muscleGroup, ')
          ..write('catalogExerciseId: $catalogExerciseId, ')
          ..write('targetSets: $targetSets, ')
          ..write('targetReps: $targetReps, ')
          ..write('defaultMilliLb: $defaultMilliLb')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    name,
    position,
    createdAtMs,
    muscleGroup,
    catalogExerciseId,
    targetSets,
    targetReps,
    defaultMilliLb,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionExercise &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.name == this.name &&
          other.position == this.position &&
          other.createdAtMs == this.createdAtMs &&
          other.muscleGroup == this.muscleGroup &&
          other.catalogExerciseId == this.catalogExerciseId &&
          other.targetSets == this.targetSets &&
          other.targetReps == this.targetReps &&
          other.defaultMilliLb == this.defaultMilliLb);
}

class SessionExercisesCompanion extends UpdateCompanion<SessionExercise> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<String> name;
  final Value<int> position;
  final Value<int> createdAtMs;
  final Value<String> muscleGroup;
  final Value<String?> catalogExerciseId;
  final Value<int?> targetSets;
  final Value<int?> targetReps;
  final Value<int?> defaultMilliLb;
  final Value<int> rowid;
  const SessionExercisesCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.name = const Value.absent(),
    this.position = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.muscleGroup = const Value.absent(),
    this.catalogExerciseId = const Value.absent(),
    this.targetSets = const Value.absent(),
    this.targetReps = const Value.absent(),
    this.defaultMilliLb = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionExercisesCompanion.insert({
    required String id,
    required String sessionId,
    required String name,
    required int position,
    required int createdAtMs,
    this.muscleGroup = const Value.absent(),
    this.catalogExerciseId = const Value.absent(),
    this.targetSets = const Value.absent(),
    this.targetReps = const Value.absent(),
    this.defaultMilliLb = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       name = Value(name),
       position = Value(position),
       createdAtMs = Value(createdAtMs);
  static Insertable<SessionExercise> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? name,
    Expression<int>? position,
    Expression<int>? createdAtMs,
    Expression<String>? muscleGroup,
    Expression<String>? catalogExerciseId,
    Expression<int>? targetSets,
    Expression<int>? targetReps,
    Expression<int>? defaultMilliLb,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (name != null) 'name': name,
      if (position != null) 'position': position,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (muscleGroup != null) 'muscle_group': muscleGroup,
      if (catalogExerciseId != null) 'catalog_exercise_id': catalogExerciseId,
      if (targetSets != null) 'target_sets': targetSets,
      if (targetReps != null) 'target_reps': targetReps,
      if (defaultMilliLb != null) 'default_milli_lb': defaultMilliLb,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionExercisesCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<String>? name,
    Value<int>? position,
    Value<int>? createdAtMs,
    Value<String>? muscleGroup,
    Value<String?>? catalogExerciseId,
    Value<int?>? targetSets,
    Value<int?>? targetReps,
    Value<int?>? defaultMilliLb,
    Value<int>? rowid,
  }) {
    return SessionExercisesCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      name: name ?? this.name,
      position: position ?? this.position,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      catalogExerciseId: catalogExerciseId ?? this.catalogExerciseId,
      targetSets: targetSets ?? this.targetSets,
      targetReps: targetReps ?? this.targetReps,
      defaultMilliLb: defaultMilliLb ?? this.defaultMilliLb,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (muscleGroup.present) {
      map['muscle_group'] = Variable<String>(muscleGroup.value);
    }
    if (catalogExerciseId.present) {
      map['catalog_exercise_id'] = Variable<String>(catalogExerciseId.value);
    }
    if (targetSets.present) {
      map['target_sets'] = Variable<int>(targetSets.value);
    }
    if (targetReps.present) {
      map['target_reps'] = Variable<int>(targetReps.value);
    }
    if (defaultMilliLb.present) {
      map['default_milli_lb'] = Variable<int>(defaultMilliLb.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionExercisesCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('muscleGroup: $muscleGroup, ')
          ..write('catalogExerciseId: $catalogExerciseId, ')
          ..write('targetSets: $targetSets, ')
          ..write('targetReps: $targetReps, ')
          ..write('defaultMilliLb: $defaultMilliLb, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSetsTable extends WorkoutSets
    with TableInfo<$WorkoutSetsTable, WorkoutSet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES session_exercises (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repetitionsMeta = const VerificationMeta(
    'repetitions',
  );
  @override
  late final GeneratedColumn<int> repetitions = GeneratedColumn<int>(
    'repetitions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightGramsMeta = const VerificationMeta(
    'weightGrams',
  );
  @override
  late final GeneratedColumn<int> weightGrams = GeneratedColumn<int>(
    'weight_grams',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMsMeta = const VerificationMeta(
    'recordedAtMs',
  );
  @override
  late final GeneratedColumn<int> recordedAtMs = GeneratedColumn<int>(
    'recorded_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightMilliLbMeta = const VerificationMeta(
    'weightMilliLb',
  );
  @override
  late final GeneratedColumn<int> weightMilliLb = GeneratedColumn<int>(
    'weight_milli_lb',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    exerciseId,
    position,
    repetitions,
    weightGrams,
    recordedAtMs,
    weightMilliLb,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_sets';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutSet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('repetitions')) {
      context.handle(
        _repetitionsMeta,
        repetitions.isAcceptableOrUnknown(
          data['repetitions']!,
          _repetitionsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_repetitionsMeta);
    }
    if (data.containsKey('weight_grams')) {
      context.handle(
        _weightGramsMeta,
        weightGrams.isAcceptableOrUnknown(
          data['weight_grams']!,
          _weightGramsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_weightGramsMeta);
    }
    if (data.containsKey('recorded_at_ms')) {
      context.handle(
        _recordedAtMsMeta,
        recordedAtMs.isAcceptableOrUnknown(
          data['recorded_at_ms']!,
          _recordedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMsMeta);
    }
    if (data.containsKey('weight_milli_lb')) {
      context.handle(
        _weightMilliLbMeta,
        weightMilliLb.isAcceptableOrUnknown(
          data['weight_milli_lb']!,
          _weightMilliLbMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutSet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSet(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      repetitions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repetitions'],
      )!,
      weightGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weight_grams'],
      )!,
      recordedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recorded_at_ms'],
      )!,
      weightMilliLb: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weight_milli_lb'],
      ),
    );
  }

  @override
  $WorkoutSetsTable createAlias(String alias) {
    return $WorkoutSetsTable(attachedDatabase, alias);
  }
}

class WorkoutSet extends DataClass implements Insertable<WorkoutSet> {
  final String id;
  final String exerciseId;
  final int position;
  final int repetitions;
  final int weightGrams;
  final int recordedAtMs;
  final int? weightMilliLb;
  const WorkoutSet({
    required this.id,
    required this.exerciseId,
    required this.position,
    required this.repetitions,
    required this.weightGrams,
    required this.recordedAtMs,
    this.weightMilliLb,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['position'] = Variable<int>(position);
    map['repetitions'] = Variable<int>(repetitions);
    map['weight_grams'] = Variable<int>(weightGrams);
    map['recorded_at_ms'] = Variable<int>(recordedAtMs);
    if (!nullToAbsent || weightMilliLb != null) {
      map['weight_milli_lb'] = Variable<int>(weightMilliLb);
    }
    return map;
  }

  WorkoutSetsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSetsCompanion(
      id: Value(id),
      exerciseId: Value(exerciseId),
      position: Value(position),
      repetitions: Value(repetitions),
      weightGrams: Value(weightGrams),
      recordedAtMs: Value(recordedAtMs),
      weightMilliLb: weightMilliLb == null && nullToAbsent
          ? const Value.absent()
          : Value(weightMilliLb),
    );
  }

  factory WorkoutSet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSet(
      id: serializer.fromJson<String>(json['id']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      position: serializer.fromJson<int>(json['position']),
      repetitions: serializer.fromJson<int>(json['repetitions']),
      weightGrams: serializer.fromJson<int>(json['weightGrams']),
      recordedAtMs: serializer.fromJson<int>(json['recordedAtMs']),
      weightMilliLb: serializer.fromJson<int?>(json['weightMilliLb']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'position': serializer.toJson<int>(position),
      'repetitions': serializer.toJson<int>(repetitions),
      'weightGrams': serializer.toJson<int>(weightGrams),
      'recordedAtMs': serializer.toJson<int>(recordedAtMs),
      'weightMilliLb': serializer.toJson<int?>(weightMilliLb),
    };
  }

  WorkoutSet copyWith({
    String? id,
    String? exerciseId,
    int? position,
    int? repetitions,
    int? weightGrams,
    int? recordedAtMs,
    Value<int?> weightMilliLb = const Value.absent(),
  }) => WorkoutSet(
    id: id ?? this.id,
    exerciseId: exerciseId ?? this.exerciseId,
    position: position ?? this.position,
    repetitions: repetitions ?? this.repetitions,
    weightGrams: weightGrams ?? this.weightGrams,
    recordedAtMs: recordedAtMs ?? this.recordedAtMs,
    weightMilliLb: weightMilliLb.present
        ? weightMilliLb.value
        : this.weightMilliLb,
  );
  WorkoutSet copyWithCompanion(WorkoutSetsCompanion data) {
    return WorkoutSet(
      id: data.id.present ? data.id.value : this.id,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      position: data.position.present ? data.position.value : this.position,
      repetitions: data.repetitions.present
          ? data.repetitions.value
          : this.repetitions,
      weightGrams: data.weightGrams.present
          ? data.weightGrams.value
          : this.weightGrams,
      recordedAtMs: data.recordedAtMs.present
          ? data.recordedAtMs.value
          : this.recordedAtMs,
      weightMilliLb: data.weightMilliLb.present
          ? data.weightMilliLb.value
          : this.weightMilliLb,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSet(')
          ..write('id: $id, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('position: $position, ')
          ..write('repetitions: $repetitions, ')
          ..write('weightGrams: $weightGrams, ')
          ..write('recordedAtMs: $recordedAtMs, ')
          ..write('weightMilliLb: $weightMilliLb')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    exerciseId,
    position,
    repetitions,
    weightGrams,
    recordedAtMs,
    weightMilliLb,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSet &&
          other.id == this.id &&
          other.exerciseId == this.exerciseId &&
          other.position == this.position &&
          other.repetitions == this.repetitions &&
          other.weightGrams == this.weightGrams &&
          other.recordedAtMs == this.recordedAtMs &&
          other.weightMilliLb == this.weightMilliLb);
}

class WorkoutSetsCompanion extends UpdateCompanion<WorkoutSet> {
  final Value<String> id;
  final Value<String> exerciseId;
  final Value<int> position;
  final Value<int> repetitions;
  final Value<int> weightGrams;
  final Value<int> recordedAtMs;
  final Value<int?> weightMilliLb;
  final Value<int> rowid;
  const WorkoutSetsCompanion({
    this.id = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.position = const Value.absent(),
    this.repetitions = const Value.absent(),
    this.weightGrams = const Value.absent(),
    this.recordedAtMs = const Value.absent(),
    this.weightMilliLb = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutSetsCompanion.insert({
    required String id,
    required String exerciseId,
    required int position,
    required int repetitions,
    required int weightGrams,
    required int recordedAtMs,
    this.weightMilliLb = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       exerciseId = Value(exerciseId),
       position = Value(position),
       repetitions = Value(repetitions),
       weightGrams = Value(weightGrams),
       recordedAtMs = Value(recordedAtMs);
  static Insertable<WorkoutSet> custom({
    Expression<String>? id,
    Expression<String>? exerciseId,
    Expression<int>? position,
    Expression<int>? repetitions,
    Expression<int>? weightGrams,
    Expression<int>? recordedAtMs,
    Expression<int>? weightMilliLb,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (position != null) 'position': position,
      if (repetitions != null) 'repetitions': repetitions,
      if (weightGrams != null) 'weight_grams': weightGrams,
      if (recordedAtMs != null) 'recorded_at_ms': recordedAtMs,
      if (weightMilliLb != null) 'weight_milli_lb': weightMilliLb,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutSetsCompanion copyWith({
    Value<String>? id,
    Value<String>? exerciseId,
    Value<int>? position,
    Value<int>? repetitions,
    Value<int>? weightGrams,
    Value<int>? recordedAtMs,
    Value<int?>? weightMilliLb,
    Value<int>? rowid,
  }) {
    return WorkoutSetsCompanion(
      id: id ?? this.id,
      exerciseId: exerciseId ?? this.exerciseId,
      position: position ?? this.position,
      repetitions: repetitions ?? this.repetitions,
      weightGrams: weightGrams ?? this.weightGrams,
      recordedAtMs: recordedAtMs ?? this.recordedAtMs,
      weightMilliLb: weightMilliLb ?? this.weightMilliLb,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (repetitions.present) {
      map['repetitions'] = Variable<int>(repetitions.value);
    }
    if (weightGrams.present) {
      map['weight_grams'] = Variable<int>(weightGrams.value);
    }
    if (recordedAtMs.present) {
      map['recorded_at_ms'] = Variable<int>(recordedAtMs.value);
    }
    if (weightMilliLb.present) {
      map['weight_milli_lb'] = Variable<int>(weightMilliLb.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSetsCompanion(')
          ..write('id: $id, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('position: $position, ')
          ..write('repetitions: $repetitions, ')
          ..write('weightGrams: $weightGrams, ')
          ..write('recordedAtMs: $recordedAtMs, ')
          ..write('weightMilliLb: $weightMilliLb, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalMetadataTable extends LocalMetadata
    with TableInfo<$LocalMetadataTable, LocalMetadataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalMetadataTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'local_metadata';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalMetadataData> instance, {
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
  LocalMetadataData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalMetadataData(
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
  $LocalMetadataTable createAlias(String alias) {
    return $LocalMetadataTable(attachedDatabase, alias);
  }
}

class LocalMetadataData extends DataClass
    implements Insertable<LocalMetadataData> {
  final String key;
  final String value;
  const LocalMetadataData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  LocalMetadataCompanion toCompanion(bool nullToAbsent) {
    return LocalMetadataCompanion(key: Value(key), value: Value(value));
  }

  factory LocalMetadataData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalMetadataData(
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

  LocalMetadataData copyWith({String? key, String? value}) =>
      LocalMetadataData(key: key ?? this.key, value: value ?? this.value);
  LocalMetadataData copyWithCompanion(LocalMetadataCompanion data) {
    return LocalMetadataData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalMetadataData(')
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
      (other is LocalMetadataData &&
          other.key == this.key &&
          other.value == this.value);
}

class LocalMetadataCompanion extends UpdateCompanion<LocalMetadataData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const LocalMetadataCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalMetadataCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<LocalMetadataData> custom({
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

  LocalMetadataCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return LocalMetadataCompanion(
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
    return (StringBuffer('LocalMetadataCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingOperationsTable extends PendingOperations
    with TableInfo<$PendingOperationsTable, PendingOperation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingOperationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_sessions (id)',
    ),
  );
  static const VerificationMeta _baseRevisionMeta = const VerificationMeta(
    'baseRevision',
  );
  @override
  late final GeneratedColumn<int> baseRevision = GeneratedColumn<int>(
    'base_revision',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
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
  static const VerificationMeta _payloadSha256Meta = const VerificationMeta(
    'payloadSha256',
  );
  @override
  late final GeneratedColumn<String> payloadSha256 = GeneratedColumn<String>(
    'payload_sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    baseRevision,
    revision,
    createdAtMs,
    payloadJson,
    payloadSha256,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_operations';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingOperation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('base_revision')) {
      context.handle(
        _baseRevisionMeta,
        baseRevision.isAcceptableOrUnknown(
          data['base_revision']!,
          _baseRevisionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_baseRevisionMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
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
    if (data.containsKey('payload_sha256')) {
      context.handle(
        _payloadSha256Meta,
        payloadSha256.isAcceptableOrUnknown(
          data['payload_sha256']!,
          _payloadSha256Meta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadSha256Meta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendingOperation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingOperation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      baseRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_revision'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      payloadSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_sha256'],
      )!,
    );
  }

  @override
  $PendingOperationsTable createAlias(String alias) {
    return $PendingOperationsTable(attachedDatabase, alias);
  }
}

class PendingOperation extends DataClass
    implements Insertable<PendingOperation> {
  final String id;
  final String sessionId;
  final int baseRevision;
  final int revision;
  final int createdAtMs;
  final String payloadJson;
  final String payloadSha256;
  const PendingOperation({
    required this.id,
    required this.sessionId,
    required this.baseRevision,
    required this.revision,
    required this.createdAtMs,
    required this.payloadJson,
    required this.payloadSha256,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['base_revision'] = Variable<int>(baseRevision);
    map['revision'] = Variable<int>(revision);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['payload_json'] = Variable<String>(payloadJson);
    map['payload_sha256'] = Variable<String>(payloadSha256);
    return map;
  }

  PendingOperationsCompanion toCompanion(bool nullToAbsent) {
    return PendingOperationsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      baseRevision: Value(baseRevision),
      revision: Value(revision),
      createdAtMs: Value(createdAtMs),
      payloadJson: Value(payloadJson),
      payloadSha256: Value(payloadSha256),
    );
  }

  factory PendingOperation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingOperation(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      baseRevision: serializer.fromJson<int>(json['baseRevision']),
      revision: serializer.fromJson<int>(json['revision']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      payloadSha256: serializer.fromJson<String>(json['payloadSha256']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'baseRevision': serializer.toJson<int>(baseRevision),
      'revision': serializer.toJson<int>(revision),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'payloadSha256': serializer.toJson<String>(payloadSha256),
    };
  }

  PendingOperation copyWith({
    String? id,
    String? sessionId,
    int? baseRevision,
    int? revision,
    int? createdAtMs,
    String? payloadJson,
    String? payloadSha256,
  }) => PendingOperation(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    baseRevision: baseRevision ?? this.baseRevision,
    revision: revision ?? this.revision,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    payloadJson: payloadJson ?? this.payloadJson,
    payloadSha256: payloadSha256 ?? this.payloadSha256,
  );
  PendingOperation copyWithCompanion(PendingOperationsCompanion data) {
    return PendingOperation(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      baseRevision: data.baseRevision.present
          ? data.baseRevision.value
          : this.baseRevision,
      revision: data.revision.present ? data.revision.value : this.revision,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      payloadSha256: data.payloadSha256.present
          ? data.payloadSha256.value
          : this.payloadSha256,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingOperation(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('baseRevision: $baseRevision, ')
          ..write('revision: $revision, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('payloadSha256: $payloadSha256')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    baseRevision,
    revision,
    createdAtMs,
    payloadJson,
    payloadSha256,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingOperation &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.baseRevision == this.baseRevision &&
          other.revision == this.revision &&
          other.createdAtMs == this.createdAtMs &&
          other.payloadJson == this.payloadJson &&
          other.payloadSha256 == this.payloadSha256);
}

class PendingOperationsCompanion extends UpdateCompanion<PendingOperation> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<int> baseRevision;
  final Value<int> revision;
  final Value<int> createdAtMs;
  final Value<String> payloadJson;
  final Value<String> payloadSha256;
  final Value<int> rowid;
  const PendingOperationsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.baseRevision = const Value.absent(),
    this.revision = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.payloadSha256 = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingOperationsCompanion.insert({
    required String id,
    required String sessionId,
    required int baseRevision,
    required int revision,
    required int createdAtMs,
    required String payloadJson,
    required String payloadSha256,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       baseRevision = Value(baseRevision),
       revision = Value(revision),
       createdAtMs = Value(createdAtMs),
       payloadJson = Value(payloadJson),
       payloadSha256 = Value(payloadSha256);
  static Insertable<PendingOperation> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<int>? baseRevision,
    Expression<int>? revision,
    Expression<int>? createdAtMs,
    Expression<String>? payloadJson,
    Expression<String>? payloadSha256,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (baseRevision != null) 'base_revision': baseRevision,
      if (revision != null) 'revision': revision,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (payloadSha256 != null) 'payload_sha256': payloadSha256,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingOperationsCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<int>? baseRevision,
    Value<int>? revision,
    Value<int>? createdAtMs,
    Value<String>? payloadJson,
    Value<String>? payloadSha256,
    Value<int>? rowid,
  }) {
    return PendingOperationsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      baseRevision: baseRevision ?? this.baseRevision,
      revision: revision ?? this.revision,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      payloadJson: payloadJson ?? this.payloadJson,
      payloadSha256: payloadSha256 ?? this.payloadSha256,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (baseRevision.present) {
      map['base_revision'] = Variable<int>(baseRevision.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (payloadSha256.present) {
      map['payload_sha256'] = Variable<String>(payloadSha256.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingOperationsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('baseRevision: $baseRevision, ')
          ..write('revision: $revision, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('payloadSha256: $payloadSha256, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RunSessionsTable extends RunSessions
    with TableInfo<$RunSessionsTable, RunSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RunSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _performedOnMeta = const VerificationMeta(
    'performedOn',
  );
  @override
  late final GeneratedColumn<String> performedOn = GeneratedColumn<String>(
    'performed_on',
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
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elapsedMsMeta = const VerificationMeta(
    'elapsedMs',
  );
  @override
  late final GeneratedColumn<int> elapsedMs = GeneratedColumn<int>(
    'elapsed_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timerStartedAtMsMeta = const VerificationMeta(
    'timerStartedAtMs',
  );
  @override
  late final GeneratedColumn<int> timerStartedAtMs = GeneratedColumn<int>(
    'timer_started_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _distanceMmMeta = const VerificationMeta(
    'distanceMm',
  );
  @override
  late final GeneratedColumn<int> distanceMm = GeneratedColumn<int>(
    'distance_mm',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkpointAtMsMeta = const VerificationMeta(
    'checkpointAtMs',
  );
  @override
  late final GeneratedColumn<int> checkpointAtMs = GeneratedColumn<int>(
    'checkpoint_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    performedOn,
    source,
    status,
    elapsedMs,
    timerStartedAtMs,
    distanceMm,
    createdAtMs,
    checkpointAtMs,
    deletedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'run_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<RunSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('performed_on')) {
      context.handle(
        _performedOnMeta,
        performedOn.isAcceptableOrUnknown(
          data['performed_on']!,
          _performedOnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_performedOnMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('elapsed_ms')) {
      context.handle(
        _elapsedMsMeta,
        elapsedMs.isAcceptableOrUnknown(data['elapsed_ms']!, _elapsedMsMeta),
      );
    } else if (isInserting) {
      context.missing(_elapsedMsMeta);
    }
    if (data.containsKey('timer_started_at_ms')) {
      context.handle(
        _timerStartedAtMsMeta,
        timerStartedAtMs.isAcceptableOrUnknown(
          data['timer_started_at_ms']!,
          _timerStartedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('distance_mm')) {
      context.handle(
        _distanceMmMeta,
        distanceMm.isAcceptableOrUnknown(data['distance_mm']!, _distanceMmMeta),
      );
    } else if (isInserting) {
      context.missing(_distanceMmMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('checkpoint_at_ms')) {
      context.handle(
        _checkpointAtMsMeta,
        checkpointAtMs.isAcceptableOrUnknown(
          data['checkpoint_at_ms']!,
          _checkpointAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_checkpointAtMsMeta);
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RunSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RunSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      performedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}performed_on'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      elapsedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_ms'],
      )!,
      timerStartedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timer_started_at_ms'],
      ),
      distanceMm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}distance_mm'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      checkpointAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}checkpoint_at_ms'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
    );
  }

  @override
  $RunSessionsTable createAlias(String alias) {
    return $RunSessionsTable(attachedDatabase, alias);
  }
}

class RunSession extends DataClass implements Insertable<RunSession> {
  final String id;
  final String performedOn;
  final String source;
  final String status;
  final int elapsedMs;
  final int? timerStartedAtMs;
  final int distanceMm;
  final int createdAtMs;
  final int checkpointAtMs;
  final int? deletedAtMs;
  const RunSession({
    required this.id,
    required this.performedOn,
    required this.source,
    required this.status,
    required this.elapsedMs,
    this.timerStartedAtMs,
    required this.distanceMm,
    required this.createdAtMs,
    required this.checkpointAtMs,
    this.deletedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['performed_on'] = Variable<String>(performedOn);
    map['source'] = Variable<String>(source);
    map['status'] = Variable<String>(status);
    map['elapsed_ms'] = Variable<int>(elapsedMs);
    if (!nullToAbsent || timerStartedAtMs != null) {
      map['timer_started_at_ms'] = Variable<int>(timerStartedAtMs);
    }
    map['distance_mm'] = Variable<int>(distanceMm);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['checkpoint_at_ms'] = Variable<int>(checkpointAtMs);
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    return map;
  }

  RunSessionsCompanion toCompanion(bool nullToAbsent) {
    return RunSessionsCompanion(
      id: Value(id),
      performedOn: Value(performedOn),
      source: Value(source),
      status: Value(status),
      elapsedMs: Value(elapsedMs),
      timerStartedAtMs: timerStartedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(timerStartedAtMs),
      distanceMm: Value(distanceMm),
      createdAtMs: Value(createdAtMs),
      checkpointAtMs: Value(checkpointAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
    );
  }

  factory RunSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RunSession(
      id: serializer.fromJson<String>(json['id']),
      performedOn: serializer.fromJson<String>(json['performedOn']),
      source: serializer.fromJson<String>(json['source']),
      status: serializer.fromJson<String>(json['status']),
      elapsedMs: serializer.fromJson<int>(json['elapsedMs']),
      timerStartedAtMs: serializer.fromJson<int?>(json['timerStartedAtMs']),
      distanceMm: serializer.fromJson<int>(json['distanceMm']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      checkpointAtMs: serializer.fromJson<int>(json['checkpointAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'performedOn': serializer.toJson<String>(performedOn),
      'source': serializer.toJson<String>(source),
      'status': serializer.toJson<String>(status),
      'elapsedMs': serializer.toJson<int>(elapsedMs),
      'timerStartedAtMs': serializer.toJson<int?>(timerStartedAtMs),
      'distanceMm': serializer.toJson<int>(distanceMm),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'checkpointAtMs': serializer.toJson<int>(checkpointAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
    };
  }

  RunSession copyWith({
    String? id,
    String? performedOn,
    String? source,
    String? status,
    int? elapsedMs,
    Value<int?> timerStartedAtMs = const Value.absent(),
    int? distanceMm,
    int? createdAtMs,
    int? checkpointAtMs,
    Value<int?> deletedAtMs = const Value.absent(),
  }) => RunSession(
    id: id ?? this.id,
    performedOn: performedOn ?? this.performedOn,
    source: source ?? this.source,
    status: status ?? this.status,
    elapsedMs: elapsedMs ?? this.elapsedMs,
    timerStartedAtMs: timerStartedAtMs.present
        ? timerStartedAtMs.value
        : this.timerStartedAtMs,
    distanceMm: distanceMm ?? this.distanceMm,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    checkpointAtMs: checkpointAtMs ?? this.checkpointAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
  );
  RunSession copyWithCompanion(RunSessionsCompanion data) {
    return RunSession(
      id: data.id.present ? data.id.value : this.id,
      performedOn: data.performedOn.present
          ? data.performedOn.value
          : this.performedOn,
      source: data.source.present ? data.source.value : this.source,
      status: data.status.present ? data.status.value : this.status,
      elapsedMs: data.elapsedMs.present ? data.elapsedMs.value : this.elapsedMs,
      timerStartedAtMs: data.timerStartedAtMs.present
          ? data.timerStartedAtMs.value
          : this.timerStartedAtMs,
      distanceMm: data.distanceMm.present
          ? data.distanceMm.value
          : this.distanceMm,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      checkpointAtMs: data.checkpointAtMs.present
          ? data.checkpointAtMs.value
          : this.checkpointAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RunSession(')
          ..write('id: $id, ')
          ..write('performedOn: $performedOn, ')
          ..write('source: $source, ')
          ..write('status: $status, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('timerStartedAtMs: $timerStartedAtMs, ')
          ..write('distanceMm: $distanceMm, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('checkpointAtMs: $checkpointAtMs, ')
          ..write('deletedAtMs: $deletedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    performedOn,
    source,
    status,
    elapsedMs,
    timerStartedAtMs,
    distanceMm,
    createdAtMs,
    checkpointAtMs,
    deletedAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RunSession &&
          other.id == this.id &&
          other.performedOn == this.performedOn &&
          other.source == this.source &&
          other.status == this.status &&
          other.elapsedMs == this.elapsedMs &&
          other.timerStartedAtMs == this.timerStartedAtMs &&
          other.distanceMm == this.distanceMm &&
          other.createdAtMs == this.createdAtMs &&
          other.checkpointAtMs == this.checkpointAtMs &&
          other.deletedAtMs == this.deletedAtMs);
}

class RunSessionsCompanion extends UpdateCompanion<RunSession> {
  final Value<String> id;
  final Value<String> performedOn;
  final Value<String> source;
  final Value<String> status;
  final Value<int> elapsedMs;
  final Value<int?> timerStartedAtMs;
  final Value<int> distanceMm;
  final Value<int> createdAtMs;
  final Value<int> checkpointAtMs;
  final Value<int?> deletedAtMs;
  final Value<int> rowid;
  const RunSessionsCompanion({
    this.id = const Value.absent(),
    this.performedOn = const Value.absent(),
    this.source = const Value.absent(),
    this.status = const Value.absent(),
    this.elapsedMs = const Value.absent(),
    this.timerStartedAtMs = const Value.absent(),
    this.distanceMm = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.checkpointAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RunSessionsCompanion.insert({
    required String id,
    required String performedOn,
    required String source,
    required String status,
    required int elapsedMs,
    this.timerStartedAtMs = const Value.absent(),
    required int distanceMm,
    required int createdAtMs,
    required int checkpointAtMs,
    this.deletedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       performedOn = Value(performedOn),
       source = Value(source),
       status = Value(status),
       elapsedMs = Value(elapsedMs),
       distanceMm = Value(distanceMm),
       createdAtMs = Value(createdAtMs),
       checkpointAtMs = Value(checkpointAtMs);
  static Insertable<RunSession> custom({
    Expression<String>? id,
    Expression<String>? performedOn,
    Expression<String>? source,
    Expression<String>? status,
    Expression<int>? elapsedMs,
    Expression<int>? timerStartedAtMs,
    Expression<int>? distanceMm,
    Expression<int>? createdAtMs,
    Expression<int>? checkpointAtMs,
    Expression<int>? deletedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (performedOn != null) 'performed_on': performedOn,
      if (source != null) 'source': source,
      if (status != null) 'status': status,
      if (elapsedMs != null) 'elapsed_ms': elapsedMs,
      if (timerStartedAtMs != null) 'timer_started_at_ms': timerStartedAtMs,
      if (distanceMm != null) 'distance_mm': distanceMm,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (checkpointAtMs != null) 'checkpoint_at_ms': checkpointAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RunSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? performedOn,
    Value<String>? source,
    Value<String>? status,
    Value<int>? elapsedMs,
    Value<int?>? timerStartedAtMs,
    Value<int>? distanceMm,
    Value<int>? createdAtMs,
    Value<int>? checkpointAtMs,
    Value<int?>? deletedAtMs,
    Value<int>? rowid,
  }) {
    return RunSessionsCompanion(
      id: id ?? this.id,
      performedOn: performedOn ?? this.performedOn,
      source: source ?? this.source,
      status: status ?? this.status,
      elapsedMs: elapsedMs ?? this.elapsedMs,
      timerStartedAtMs: timerStartedAtMs ?? this.timerStartedAtMs,
      distanceMm: distanceMm ?? this.distanceMm,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      checkpointAtMs: checkpointAtMs ?? this.checkpointAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (performedOn.present) {
      map['performed_on'] = Variable<String>(performedOn.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (elapsedMs.present) {
      map['elapsed_ms'] = Variable<int>(elapsedMs.value);
    }
    if (timerStartedAtMs.present) {
      map['timer_started_at_ms'] = Variable<int>(timerStartedAtMs.value);
    }
    if (distanceMm.present) {
      map['distance_mm'] = Variable<int>(distanceMm.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (checkpointAtMs.present) {
      map['checkpoint_at_ms'] = Variable<int>(checkpointAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RunSessionsCompanion(')
          ..write('id: $id, ')
          ..write('performedOn: $performedOn, ')
          ..write('source: $source, ')
          ..write('status: $status, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('timerStartedAtMs: $timerStartedAtMs, ')
          ..write('distanceMm: $distanceMm, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('checkpointAtMs: $checkpointAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RunPointsTable extends RunPoints
    with TableInfo<$RunPointsTable, RunPoint> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RunPointsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _runIdMeta = const VerificationMeta('runId');
  @override
  late final GeneratedColumn<String> runId = GeneratedColumn<String>(
    'run_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES run_sessions (id)',
    ),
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
  static const VerificationMeta _measuredAtMsMeta = const VerificationMeta(
    'measuredAtMs',
  );
  @override
  late final GeneratedColumn<int> measuredAtMs = GeneratedColumn<int>(
    'measured_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deltaMmMeta = const VerificationMeta(
    'deltaMm',
  );
  @override
  late final GeneratedColumn<int> deltaMm = GeneratedColumn<int>(
    'delta_mm',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    runId,
    latitude,
    longitude,
    accuracy,
    measuredAtMs,
    deltaMm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'run_points';
  @override
  VerificationContext validateIntegrity(
    Insertable<RunPoint> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('run_id')) {
      context.handle(
        _runIdMeta,
        runId.isAcceptableOrUnknown(data['run_id']!, _runIdMeta),
      );
    } else if (isInserting) {
      context.missing(_runIdMeta);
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
    if (data.containsKey('measured_at_ms')) {
      context.handle(
        _measuredAtMsMeta,
        measuredAtMs.isAcceptableOrUnknown(
          data['measured_at_ms']!,
          _measuredAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_measuredAtMsMeta);
    }
    if (data.containsKey('delta_mm')) {
      context.handle(
        _deltaMmMeta,
        deltaMm.isAcceptableOrUnknown(data['delta_mm']!, _deltaMmMeta),
      );
    } else if (isInserting) {
      context.missing(_deltaMmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RunPoint map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RunPoint(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      runId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}run_id'],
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
      measuredAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}measured_at_ms'],
      )!,
      deltaMm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}delta_mm'],
      )!,
    );
  }

  @override
  $RunPointsTable createAlias(String alias) {
    return $RunPointsTable(attachedDatabase, alias);
  }
}

class RunPoint extends DataClass implements Insertable<RunPoint> {
  final String id;
  final String runId;
  final double latitude;
  final double longitude;
  final double accuracy;
  final int measuredAtMs;
  final int deltaMm;
  const RunPoint({
    required this.id,
    required this.runId,
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.measuredAtMs,
    required this.deltaMm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['run_id'] = Variable<String>(runId);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['accuracy'] = Variable<double>(accuracy);
    map['measured_at_ms'] = Variable<int>(measuredAtMs);
    map['delta_mm'] = Variable<int>(deltaMm);
    return map;
  }

  RunPointsCompanion toCompanion(bool nullToAbsent) {
    return RunPointsCompanion(
      id: Value(id),
      runId: Value(runId),
      latitude: Value(latitude),
      longitude: Value(longitude),
      accuracy: Value(accuracy),
      measuredAtMs: Value(measuredAtMs),
      deltaMm: Value(deltaMm),
    );
  }

  factory RunPoint.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RunPoint(
      id: serializer.fromJson<String>(json['id']),
      runId: serializer.fromJson<String>(json['runId']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      accuracy: serializer.fromJson<double>(json['accuracy']),
      measuredAtMs: serializer.fromJson<int>(json['measuredAtMs']),
      deltaMm: serializer.fromJson<int>(json['deltaMm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'runId': serializer.toJson<String>(runId),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'accuracy': serializer.toJson<double>(accuracy),
      'measuredAtMs': serializer.toJson<int>(measuredAtMs),
      'deltaMm': serializer.toJson<int>(deltaMm),
    };
  }

  RunPoint copyWith({
    String? id,
    String? runId,
    double? latitude,
    double? longitude,
    double? accuracy,
    int? measuredAtMs,
    int? deltaMm,
  }) => RunPoint(
    id: id ?? this.id,
    runId: runId ?? this.runId,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    accuracy: accuracy ?? this.accuracy,
    measuredAtMs: measuredAtMs ?? this.measuredAtMs,
    deltaMm: deltaMm ?? this.deltaMm,
  );
  RunPoint copyWithCompanion(RunPointsCompanion data) {
    return RunPoint(
      id: data.id.present ? data.id.value : this.id,
      runId: data.runId.present ? data.runId.value : this.runId,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      accuracy: data.accuracy.present ? data.accuracy.value : this.accuracy,
      measuredAtMs: data.measuredAtMs.present
          ? data.measuredAtMs.value
          : this.measuredAtMs,
      deltaMm: data.deltaMm.present ? data.deltaMm.value : this.deltaMm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RunPoint(')
          ..write('id: $id, ')
          ..write('runId: $runId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracy: $accuracy, ')
          ..write('measuredAtMs: $measuredAtMs, ')
          ..write('deltaMm: $deltaMm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    runId,
    latitude,
    longitude,
    accuracy,
    measuredAtMs,
    deltaMm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RunPoint &&
          other.id == this.id &&
          other.runId == this.runId &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.accuracy == this.accuracy &&
          other.measuredAtMs == this.measuredAtMs &&
          other.deltaMm == this.deltaMm);
}

class RunPointsCompanion extends UpdateCompanion<RunPoint> {
  final Value<String> id;
  final Value<String> runId;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<double> accuracy;
  final Value<int> measuredAtMs;
  final Value<int> deltaMm;
  final Value<int> rowid;
  const RunPointsCompanion({
    this.id = const Value.absent(),
    this.runId = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracy = const Value.absent(),
    this.measuredAtMs = const Value.absent(),
    this.deltaMm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RunPointsCompanion.insert({
    required String id,
    required String runId,
    required double latitude,
    required double longitude,
    required double accuracy,
    required int measuredAtMs,
    required int deltaMm,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       runId = Value(runId),
       latitude = Value(latitude),
       longitude = Value(longitude),
       accuracy = Value(accuracy),
       measuredAtMs = Value(measuredAtMs),
       deltaMm = Value(deltaMm);
  static Insertable<RunPoint> custom({
    Expression<String>? id,
    Expression<String>? runId,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? accuracy,
    Expression<int>? measuredAtMs,
    Expression<int>? deltaMm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (runId != null) 'run_id': runId,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracy != null) 'accuracy': accuracy,
      if (measuredAtMs != null) 'measured_at_ms': measuredAtMs,
      if (deltaMm != null) 'delta_mm': deltaMm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RunPointsCompanion copyWith({
    Value<String>? id,
    Value<String>? runId,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<double>? accuracy,
    Value<int>? measuredAtMs,
    Value<int>? deltaMm,
    Value<int>? rowid,
  }) {
    return RunPointsCompanion(
      id: id ?? this.id,
      runId: runId ?? this.runId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracy: accuracy ?? this.accuracy,
      measuredAtMs: measuredAtMs ?? this.measuredAtMs,
      deltaMm: deltaMm ?? this.deltaMm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (runId.present) {
      map['run_id'] = Variable<String>(runId.value);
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
    if (measuredAtMs.present) {
      map['measured_at_ms'] = Variable<int>(measuredAtMs.value);
    }
    if (deltaMm.present) {
      map['delta_mm'] = Variable<int>(deltaMm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RunPointsCompanion(')
          ..write('id: $id, ')
          ..write('runId: $runId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracy: $accuracy, ')
          ..write('measuredAtMs: $measuredAtMs, ')
          ..write('deltaMm: $deltaMm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MealMenusTable extends MealMenus
    with TableInfo<$MealMenusTable, MealMenu> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealMenusTable(this.attachedDatabase, [this._alias]);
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kcalMeta = const VerificationMeta('kcal');
  @override
  late final GeneratedColumn<int> kcal = GeneratedColumn<int>(
    'kcal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mealTypeMeta = const VerificationMeta(
    'mealType',
  );
  @override
  late final GeneratedColumn<String> mealType = GeneratedColumn<String>(
    'meal_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _componentsJsonMeta = const VerificationMeta(
    'componentsJson',
  );
  @override
  late final GeneratedColumn<String> componentsJson = GeneratedColumn<String>(
    'components_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    kcal,
    mealType,
    updatedAtMs,
    componentsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_menus';
  @override
  VerificationContext validateIntegrity(
    Insertable<MealMenu> instance, {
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
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('kcal')) {
      context.handle(
        _kcalMeta,
        kcal.isAcceptableOrUnknown(data['kcal']!, _kcalMeta),
      );
    } else if (isInserting) {
      context.missing(_kcalMeta);
    }
    if (data.containsKey('meal_type')) {
      context.handle(
        _mealTypeMeta,
        mealType.isAcceptableOrUnknown(data['meal_type']!, _mealTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mealTypeMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('components_json')) {
      context.handle(
        _componentsJsonMeta,
        componentsJson.isAcceptableOrUnknown(
          data['components_json']!,
          _componentsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MealMenu map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealMenu(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      kcal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kcal'],
      )!,
      mealType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meal_type'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      componentsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}components_json'],
      )!,
    );
  }

  @override
  $MealMenusTable createAlias(String alias) {
    return $MealMenusTable(attachedDatabase, alias);
  }
}

class MealMenu extends DataClass implements Insertable<MealMenu> {
  final String id;
  final String name;
  final String description;
  final int kcal;
  final String mealType;
  final int updatedAtMs;
  final String componentsJson;
  const MealMenu({
    required this.id,
    required this.name,
    required this.description,
    required this.kcal,
    required this.mealType,
    required this.updatedAtMs,
    required this.componentsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['kcal'] = Variable<int>(kcal);
    map['meal_type'] = Variable<String>(mealType);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    map['components_json'] = Variable<String>(componentsJson);
    return map;
  }

  MealMenusCompanion toCompanion(bool nullToAbsent) {
    return MealMenusCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      kcal: Value(kcal),
      mealType: Value(mealType),
      updatedAtMs: Value(updatedAtMs),
      componentsJson: Value(componentsJson),
    );
  }

  factory MealMenu.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealMenu(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      kcal: serializer.fromJson<int>(json['kcal']),
      mealType: serializer.fromJson<String>(json['mealType']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      componentsJson: serializer.fromJson<String>(json['componentsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'kcal': serializer.toJson<int>(kcal),
      'mealType': serializer.toJson<String>(mealType),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'componentsJson': serializer.toJson<String>(componentsJson),
    };
  }

  MealMenu copyWith({
    String? id,
    String? name,
    String? description,
    int? kcal,
    String? mealType,
    int? updatedAtMs,
    String? componentsJson,
  }) => MealMenu(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    kcal: kcal ?? this.kcal,
    mealType: mealType ?? this.mealType,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    componentsJson: componentsJson ?? this.componentsJson,
  );
  MealMenu copyWithCompanion(MealMenusCompanion data) {
    return MealMenu(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      kcal: data.kcal.present ? data.kcal.value : this.kcal,
      mealType: data.mealType.present ? data.mealType.value : this.mealType,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      componentsJson: data.componentsJson.present
          ? data.componentsJson.value
          : this.componentsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealMenu(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('kcal: $kcal, ')
          ..write('mealType: $mealType, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('componentsJson: $componentsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    kcal,
    mealType,
    updatedAtMs,
    componentsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealMenu &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.kcal == this.kcal &&
          other.mealType == this.mealType &&
          other.updatedAtMs == this.updatedAtMs &&
          other.componentsJson == this.componentsJson);
}

class MealMenusCompanion extends UpdateCompanion<MealMenu> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> description;
  final Value<int> kcal;
  final Value<String> mealType;
  final Value<int> updatedAtMs;
  final Value<String> componentsJson;
  final Value<int> rowid;
  const MealMenusCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.kcal = const Value.absent(),
    this.mealType = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.componentsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MealMenusCompanion.insert({
    required String id,
    required String name,
    required String description,
    required int kcal,
    required String mealType,
    required int updatedAtMs,
    this.componentsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       description = Value(description),
       kcal = Value(kcal),
       mealType = Value(mealType),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<MealMenu> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<int>? kcal,
    Expression<String>? mealType,
    Expression<int>? updatedAtMs,
    Expression<String>? componentsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (kcal != null) 'kcal': kcal,
      if (mealType != null) 'meal_type': mealType,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (componentsJson != null) 'components_json': componentsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MealMenusCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? description,
    Value<int>? kcal,
    Value<String>? mealType,
    Value<int>? updatedAtMs,
    Value<String>? componentsJson,
    Value<int>? rowid,
  }) {
    return MealMenusCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      kcal: kcal ?? this.kcal,
      mealType: mealType ?? this.mealType,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      componentsJson: componentsJson ?? this.componentsJson,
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
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (kcal.present) {
      map['kcal'] = Variable<int>(kcal.value);
    }
    if (mealType.present) {
      map['meal_type'] = Variable<String>(mealType.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (componentsJson.present) {
      map['components_json'] = Variable<String>(componentsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealMenusCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('kcal: $kcal, ')
          ..write('mealType: $mealType, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('componentsJson: $componentsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MealEntriesTable extends MealEntries
    with TableInfo<$MealEntriesTable, MealEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _performedOnMeta = const VerificationMeta(
    'performedOn',
  );
  @override
  late final GeneratedColumn<String> performedOn = GeneratedColumn<String>(
    'performed_on',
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
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kcalMeta = const VerificationMeta('kcal');
  @override
  late final GeneratedColumn<int> kcal = GeneratedColumn<int>(
    'kcal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mealTypeMeta = const VerificationMeta(
    'mealType',
  );
  @override
  late final GeneratedColumn<String> mealType = GeneratedColumn<String>(
    'meal_type',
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
  static const VerificationMeta _menuIdMeta = const VerificationMeta('menuId');
  @override
  late final GeneratedColumn<String> menuId = GeneratedColumn<String>(
    'menu_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minuteOfDayMeta = const VerificationMeta(
    'minuteOfDay',
  );
  @override
  late final GeneratedColumn<int> minuteOfDay = GeneratedColumn<int>(
    'minute_of_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _componentsJsonMeta = const VerificationMeta(
    'componentsJson',
  );
  @override
  late final GeneratedColumn<String> componentsJson = GeneratedColumn<String>(
    'components_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    performedOn,
    name,
    description,
    kcal,
    mealType,
    status,
    menuId,
    createdAtMs,
    minuteOfDay,
    componentsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<MealEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('performed_on')) {
      context.handle(
        _performedOnMeta,
        performedOn.isAcceptableOrUnknown(
          data['performed_on']!,
          _performedOnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_performedOnMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('kcal')) {
      context.handle(
        _kcalMeta,
        kcal.isAcceptableOrUnknown(data['kcal']!, _kcalMeta),
      );
    } else if (isInserting) {
      context.missing(_kcalMeta);
    }
    if (data.containsKey('meal_type')) {
      context.handle(
        _mealTypeMeta,
        mealType.isAcceptableOrUnknown(data['meal_type']!, _mealTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mealTypeMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('menu_id')) {
      context.handle(
        _menuIdMeta,
        menuId.isAcceptableOrUnknown(data['menu_id']!, _menuIdMeta),
      );
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('minute_of_day')) {
      context.handle(
        _minuteOfDayMeta,
        minuteOfDay.isAcceptableOrUnknown(
          data['minute_of_day']!,
          _minuteOfDayMeta,
        ),
      );
    }
    if (data.containsKey('components_json')) {
      context.handle(
        _componentsJsonMeta,
        componentsJson.isAcceptableOrUnknown(
          data['components_json']!,
          _componentsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MealEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      performedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}performed_on'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      kcal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kcal'],
      )!,
      mealType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meal_type'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      menuId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}menu_id'],
      ),
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      minuteOfDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute_of_day'],
      ),
      componentsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}components_json'],
      )!,
    );
  }

  @override
  $MealEntriesTable createAlias(String alias) {
    return $MealEntriesTable(attachedDatabase, alias);
  }
}

class MealEntry extends DataClass implements Insertable<MealEntry> {
  final String id;
  final String performedOn;
  final String name;
  final String description;
  final int kcal;
  final String mealType;
  final String status;
  final String? menuId;
  final int createdAtMs;
  final int? minuteOfDay;
  final String componentsJson;
  const MealEntry({
    required this.id,
    required this.performedOn,
    required this.name,
    required this.description,
    required this.kcal,
    required this.mealType,
    required this.status,
    this.menuId,
    required this.createdAtMs,
    this.minuteOfDay,
    required this.componentsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['performed_on'] = Variable<String>(performedOn);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['kcal'] = Variable<int>(kcal);
    map['meal_type'] = Variable<String>(mealType);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || menuId != null) {
      map['menu_id'] = Variable<String>(menuId);
    }
    map['created_at_ms'] = Variable<int>(createdAtMs);
    if (!nullToAbsent || minuteOfDay != null) {
      map['minute_of_day'] = Variable<int>(minuteOfDay);
    }
    map['components_json'] = Variable<String>(componentsJson);
    return map;
  }

  MealEntriesCompanion toCompanion(bool nullToAbsent) {
    return MealEntriesCompanion(
      id: Value(id),
      performedOn: Value(performedOn),
      name: Value(name),
      description: Value(description),
      kcal: Value(kcal),
      mealType: Value(mealType),
      status: Value(status),
      menuId: menuId == null && nullToAbsent
          ? const Value.absent()
          : Value(menuId),
      createdAtMs: Value(createdAtMs),
      minuteOfDay: minuteOfDay == null && nullToAbsent
          ? const Value.absent()
          : Value(minuteOfDay),
      componentsJson: Value(componentsJson),
    );
  }

  factory MealEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealEntry(
      id: serializer.fromJson<String>(json['id']),
      performedOn: serializer.fromJson<String>(json['performedOn']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      kcal: serializer.fromJson<int>(json['kcal']),
      mealType: serializer.fromJson<String>(json['mealType']),
      status: serializer.fromJson<String>(json['status']),
      menuId: serializer.fromJson<String?>(json['menuId']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      minuteOfDay: serializer.fromJson<int?>(json['minuteOfDay']),
      componentsJson: serializer.fromJson<String>(json['componentsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'performedOn': serializer.toJson<String>(performedOn),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'kcal': serializer.toJson<int>(kcal),
      'mealType': serializer.toJson<String>(mealType),
      'status': serializer.toJson<String>(status),
      'menuId': serializer.toJson<String?>(menuId),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'minuteOfDay': serializer.toJson<int?>(minuteOfDay),
      'componentsJson': serializer.toJson<String>(componentsJson),
    };
  }

  MealEntry copyWith({
    String? id,
    String? performedOn,
    String? name,
    String? description,
    int? kcal,
    String? mealType,
    String? status,
    Value<String?> menuId = const Value.absent(),
    int? createdAtMs,
    Value<int?> minuteOfDay = const Value.absent(),
    String? componentsJson,
  }) => MealEntry(
    id: id ?? this.id,
    performedOn: performedOn ?? this.performedOn,
    name: name ?? this.name,
    description: description ?? this.description,
    kcal: kcal ?? this.kcal,
    mealType: mealType ?? this.mealType,
    status: status ?? this.status,
    menuId: menuId.present ? menuId.value : this.menuId,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    minuteOfDay: minuteOfDay.present ? minuteOfDay.value : this.minuteOfDay,
    componentsJson: componentsJson ?? this.componentsJson,
  );
  MealEntry copyWithCompanion(MealEntriesCompanion data) {
    return MealEntry(
      id: data.id.present ? data.id.value : this.id,
      performedOn: data.performedOn.present
          ? data.performedOn.value
          : this.performedOn,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      kcal: data.kcal.present ? data.kcal.value : this.kcal,
      mealType: data.mealType.present ? data.mealType.value : this.mealType,
      status: data.status.present ? data.status.value : this.status,
      menuId: data.menuId.present ? data.menuId.value : this.menuId,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      minuteOfDay: data.minuteOfDay.present
          ? data.minuteOfDay.value
          : this.minuteOfDay,
      componentsJson: data.componentsJson.present
          ? data.componentsJson.value
          : this.componentsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealEntry(')
          ..write('id: $id, ')
          ..write('performedOn: $performedOn, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('kcal: $kcal, ')
          ..write('mealType: $mealType, ')
          ..write('status: $status, ')
          ..write('menuId: $menuId, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('minuteOfDay: $minuteOfDay, ')
          ..write('componentsJson: $componentsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    performedOn,
    name,
    description,
    kcal,
    mealType,
    status,
    menuId,
    createdAtMs,
    minuteOfDay,
    componentsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealEntry &&
          other.id == this.id &&
          other.performedOn == this.performedOn &&
          other.name == this.name &&
          other.description == this.description &&
          other.kcal == this.kcal &&
          other.mealType == this.mealType &&
          other.status == this.status &&
          other.menuId == this.menuId &&
          other.createdAtMs == this.createdAtMs &&
          other.minuteOfDay == this.minuteOfDay &&
          other.componentsJson == this.componentsJson);
}

class MealEntriesCompanion extends UpdateCompanion<MealEntry> {
  final Value<String> id;
  final Value<String> performedOn;
  final Value<String> name;
  final Value<String> description;
  final Value<int> kcal;
  final Value<String> mealType;
  final Value<String> status;
  final Value<String?> menuId;
  final Value<int> createdAtMs;
  final Value<int?> minuteOfDay;
  final Value<String> componentsJson;
  final Value<int> rowid;
  const MealEntriesCompanion({
    this.id = const Value.absent(),
    this.performedOn = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.kcal = const Value.absent(),
    this.mealType = const Value.absent(),
    this.status = const Value.absent(),
    this.menuId = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.minuteOfDay = const Value.absent(),
    this.componentsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MealEntriesCompanion.insert({
    required String id,
    required String performedOn,
    required String name,
    required String description,
    required int kcal,
    required String mealType,
    required String status,
    this.menuId = const Value.absent(),
    required int createdAtMs,
    this.minuteOfDay = const Value.absent(),
    this.componentsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       performedOn = Value(performedOn),
       name = Value(name),
       description = Value(description),
       kcal = Value(kcal),
       mealType = Value(mealType),
       status = Value(status),
       createdAtMs = Value(createdAtMs);
  static Insertable<MealEntry> custom({
    Expression<String>? id,
    Expression<String>? performedOn,
    Expression<String>? name,
    Expression<String>? description,
    Expression<int>? kcal,
    Expression<String>? mealType,
    Expression<String>? status,
    Expression<String>? menuId,
    Expression<int>? createdAtMs,
    Expression<int>? minuteOfDay,
    Expression<String>? componentsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (performedOn != null) 'performed_on': performedOn,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (kcal != null) 'kcal': kcal,
      if (mealType != null) 'meal_type': mealType,
      if (status != null) 'status': status,
      if (menuId != null) 'menu_id': menuId,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (minuteOfDay != null) 'minute_of_day': minuteOfDay,
      if (componentsJson != null) 'components_json': componentsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MealEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? performedOn,
    Value<String>? name,
    Value<String>? description,
    Value<int>? kcal,
    Value<String>? mealType,
    Value<String>? status,
    Value<String?>? menuId,
    Value<int>? createdAtMs,
    Value<int?>? minuteOfDay,
    Value<String>? componentsJson,
    Value<int>? rowid,
  }) {
    return MealEntriesCompanion(
      id: id ?? this.id,
      performedOn: performedOn ?? this.performedOn,
      name: name ?? this.name,
      description: description ?? this.description,
      kcal: kcal ?? this.kcal,
      mealType: mealType ?? this.mealType,
      status: status ?? this.status,
      menuId: menuId ?? this.menuId,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      minuteOfDay: minuteOfDay ?? this.minuteOfDay,
      componentsJson: componentsJson ?? this.componentsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (performedOn.present) {
      map['performed_on'] = Variable<String>(performedOn.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (kcal.present) {
      map['kcal'] = Variable<int>(kcal.value);
    }
    if (mealType.present) {
      map['meal_type'] = Variable<String>(mealType.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (menuId.present) {
      map['menu_id'] = Variable<String>(menuId.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (minuteOfDay.present) {
      map['minute_of_day'] = Variable<int>(minuteOfDay.value);
    }
    if (componentsJson.present) {
      map['components_json'] = Variable<String>(componentsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealEntriesCompanion(')
          ..write('id: $id, ')
          ..write('performedOn: $performedOn, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('kcal: $kcal, ')
          ..write('mealType: $mealType, ')
          ..write('status: $status, ')
          ..write('menuId: $menuId, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('minuteOfDay: $minuteOfDay, ')
          ..write('componentsJson: $componentsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HeartSamplesTable extends HeartSamples
    with TableInfo<$HeartSamplesTable, HeartSample> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HeartSamplesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _bpmMilliMeta = const VerificationMeta(
    'bpmMilli',
  );
  @override
  late final GeneratedColumn<int> bpmMilli = GeneratedColumn<int>(
    'bpm_milli',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _measuredAtMsMeta = const VerificationMeta(
    'measuredAtMs',
  );
  @override
  late final GeneratedColumn<int> measuredAtMs = GeneratedColumn<int>(
    'measured_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _simulatedMeta = const VerificationMeta(
    'simulated',
  );
  @override
  late final GeneratedColumn<bool> simulated = GeneratedColumn<bool>(
    'simulated',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("simulated" IN (0, 1))',
    ),
  );
  static const VerificationMeta _payloadSha256Meta = const VerificationMeta(
    'payloadSha256',
  );
  @override
  late final GeneratedColumn<String> payloadSha256 = GeneratedColumn<String>(
    'payload_sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deviceId,
    bpmMilli,
    measuredAtMs,
    simulated,
    payloadSha256,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'heart_samples';
  @override
  VerificationContext validateIntegrity(
    Insertable<HeartSample> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('bpm_milli')) {
      context.handle(
        _bpmMilliMeta,
        bpmMilli.isAcceptableOrUnknown(data['bpm_milli']!, _bpmMilliMeta),
      );
    } else if (isInserting) {
      context.missing(_bpmMilliMeta);
    }
    if (data.containsKey('measured_at_ms')) {
      context.handle(
        _measuredAtMsMeta,
        measuredAtMs.isAcceptableOrUnknown(
          data['measured_at_ms']!,
          _measuredAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_measuredAtMsMeta);
    }
    if (data.containsKey('simulated')) {
      context.handle(
        _simulatedMeta,
        simulated.isAcceptableOrUnknown(data['simulated']!, _simulatedMeta),
      );
    } else if (isInserting) {
      context.missing(_simulatedMeta);
    }
    if (data.containsKey('payload_sha256')) {
      context.handle(
        _payloadSha256Meta,
        payloadSha256.isAcceptableOrUnknown(
          data['payload_sha256']!,
          _payloadSha256Meta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadSha256Meta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HeartSample map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HeartSample(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      bpmMilli: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bpm_milli'],
      )!,
      measuredAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}measured_at_ms'],
      )!,
      simulated: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}simulated'],
      )!,
      payloadSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_sha256'],
      )!,
    );
  }

  @override
  $HeartSamplesTable createAlias(String alias) {
    return $HeartSamplesTable(attachedDatabase, alias);
  }
}

class HeartSample extends DataClass implements Insertable<HeartSample> {
  final String id;
  final String deviceId;
  final int bpmMilli;
  final int measuredAtMs;
  final bool simulated;
  final String payloadSha256;
  const HeartSample({
    required this.id,
    required this.deviceId,
    required this.bpmMilli,
    required this.measuredAtMs,
    required this.simulated,
    required this.payloadSha256,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['device_id'] = Variable<String>(deviceId);
    map['bpm_milli'] = Variable<int>(bpmMilli);
    map['measured_at_ms'] = Variable<int>(measuredAtMs);
    map['simulated'] = Variable<bool>(simulated);
    map['payload_sha256'] = Variable<String>(payloadSha256);
    return map;
  }

  HeartSamplesCompanion toCompanion(bool nullToAbsent) {
    return HeartSamplesCompanion(
      id: Value(id),
      deviceId: Value(deviceId),
      bpmMilli: Value(bpmMilli),
      measuredAtMs: Value(measuredAtMs),
      simulated: Value(simulated),
      payloadSha256: Value(payloadSha256),
    );
  }

  factory HeartSample.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HeartSample(
      id: serializer.fromJson<String>(json['id']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      bpmMilli: serializer.fromJson<int>(json['bpmMilli']),
      measuredAtMs: serializer.fromJson<int>(json['measuredAtMs']),
      simulated: serializer.fromJson<bool>(json['simulated']),
      payloadSha256: serializer.fromJson<String>(json['payloadSha256']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deviceId': serializer.toJson<String>(deviceId),
      'bpmMilli': serializer.toJson<int>(bpmMilli),
      'measuredAtMs': serializer.toJson<int>(measuredAtMs),
      'simulated': serializer.toJson<bool>(simulated),
      'payloadSha256': serializer.toJson<String>(payloadSha256),
    };
  }

  HeartSample copyWith({
    String? id,
    String? deviceId,
    int? bpmMilli,
    int? measuredAtMs,
    bool? simulated,
    String? payloadSha256,
  }) => HeartSample(
    id: id ?? this.id,
    deviceId: deviceId ?? this.deviceId,
    bpmMilli: bpmMilli ?? this.bpmMilli,
    measuredAtMs: measuredAtMs ?? this.measuredAtMs,
    simulated: simulated ?? this.simulated,
    payloadSha256: payloadSha256 ?? this.payloadSha256,
  );
  HeartSample copyWithCompanion(HeartSamplesCompanion data) {
    return HeartSample(
      id: data.id.present ? data.id.value : this.id,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      bpmMilli: data.bpmMilli.present ? data.bpmMilli.value : this.bpmMilli,
      measuredAtMs: data.measuredAtMs.present
          ? data.measuredAtMs.value
          : this.measuredAtMs,
      simulated: data.simulated.present ? data.simulated.value : this.simulated,
      payloadSha256: data.payloadSha256.present
          ? data.payloadSha256.value
          : this.payloadSha256,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HeartSample(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('bpmMilli: $bpmMilli, ')
          ..write('measuredAtMs: $measuredAtMs, ')
          ..write('simulated: $simulated, ')
          ..write('payloadSha256: $payloadSha256')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deviceId,
    bpmMilli,
    measuredAtMs,
    simulated,
    payloadSha256,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HeartSample &&
          other.id == this.id &&
          other.deviceId == this.deviceId &&
          other.bpmMilli == this.bpmMilli &&
          other.measuredAtMs == this.measuredAtMs &&
          other.simulated == this.simulated &&
          other.payloadSha256 == this.payloadSha256);
}

class HeartSamplesCompanion extends UpdateCompanion<HeartSample> {
  final Value<String> id;
  final Value<String> deviceId;
  final Value<int> bpmMilli;
  final Value<int> measuredAtMs;
  final Value<bool> simulated;
  final Value<String> payloadSha256;
  final Value<int> rowid;
  const HeartSamplesCompanion({
    this.id = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.bpmMilli = const Value.absent(),
    this.measuredAtMs = const Value.absent(),
    this.simulated = const Value.absent(),
    this.payloadSha256 = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HeartSamplesCompanion.insert({
    required String id,
    required String deviceId,
    required int bpmMilli,
    required int measuredAtMs,
    required bool simulated,
    required String payloadSha256,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       deviceId = Value(deviceId),
       bpmMilli = Value(bpmMilli),
       measuredAtMs = Value(measuredAtMs),
       simulated = Value(simulated),
       payloadSha256 = Value(payloadSha256);
  static Insertable<HeartSample> custom({
    Expression<String>? id,
    Expression<String>? deviceId,
    Expression<int>? bpmMilli,
    Expression<int>? measuredAtMs,
    Expression<bool>? simulated,
    Expression<String>? payloadSha256,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deviceId != null) 'device_id': deviceId,
      if (bpmMilli != null) 'bpm_milli': bpmMilli,
      if (measuredAtMs != null) 'measured_at_ms': measuredAtMs,
      if (simulated != null) 'simulated': simulated,
      if (payloadSha256 != null) 'payload_sha256': payloadSha256,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HeartSamplesCompanion copyWith({
    Value<String>? id,
    Value<String>? deviceId,
    Value<int>? bpmMilli,
    Value<int>? measuredAtMs,
    Value<bool>? simulated,
    Value<String>? payloadSha256,
    Value<int>? rowid,
  }) {
    return HeartSamplesCompanion(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      bpmMilli: bpmMilli ?? this.bpmMilli,
      measuredAtMs: measuredAtMs ?? this.measuredAtMs,
      simulated: simulated ?? this.simulated,
      payloadSha256: payloadSha256 ?? this.payloadSha256,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (bpmMilli.present) {
      map['bpm_milli'] = Variable<int>(bpmMilli.value);
    }
    if (measuredAtMs.present) {
      map['measured_at_ms'] = Variable<int>(measuredAtMs.value);
    }
    if (simulated.present) {
      map['simulated'] = Variable<bool>(simulated.value);
    }
    if (payloadSha256.present) {
      map['payload_sha256'] = Variable<String>(payloadSha256.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HeartSamplesCompanion(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('bpmMilli: $bpmMilli, ')
          ..write('measuredAtMs: $measuredAtMs, ')
          ..write('simulated: $simulated, ')
          ..write('payloadSha256: $payloadSha256, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HealthRecordsTable extends HealthRecords
    with TableInfo<$HealthRecordsTable, HealthRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _sourcePackageMeta = const VerificationMeta(
    'sourcePackage',
  );
  @override
  late final GeneratedColumn<String> sourcePackage = GeneratedColumn<String>(
    'source_package',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _externalIdMeta = const VerificationMeta(
    'externalId',
  );
  @override
  late final GeneratedColumn<String> externalId = GeneratedColumn<String>(
    'external_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startAtMsMeta = const VerificationMeta(
    'startAtMs',
  );
  @override
  late final GeneratedColumn<int> startAtMs = GeneratedColumn<int>(
    'start_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endAtMsMeta = const VerificationMeta(
    'endAtMs',
  );
  @override
  late final GeneratedColumn<int> endAtMs = GeneratedColumn<int>(
    'end_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _offsetMinutesMeta = const VerificationMeta(
    'offsetMinutes',
  );
  @override
  late final GeneratedColumn<int> offsetMinutes = GeneratedColumn<int>(
    'offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceModifiedAtMsMeta =
      const VerificationMeta('sourceModifiedAtMs');
  @override
  late final GeneratedColumn<int> sourceModifiedAtMs = GeneratedColumn<int>(
    'source_modified_at_ms',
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
  static const VerificationMeta _payloadSha256Meta = const VerificationMeta(
    'payloadSha256',
  );
  @override
  late final GeneratedColumn<String> payloadSha256 = GeneratedColumn<String>(
    'payload_sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _importedAtMsMeta = const VerificationMeta(
    'importedAtMs',
  );
  @override
  late final GeneratedColumn<int> importedAtMs = GeneratedColumn<int>(
    'imported_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metricValueMeta = const VerificationMeta(
    'metricValue',
  );
  @override
  late final GeneratedColumn<int> metricValue = GeneratedColumn<int>(
    'metric_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sampleCountMeta = const VerificationMeta(
    'sampleCount',
  );
  @override
  late final GeneratedColumn<int> sampleCount = GeneratedColumn<int>(
    'sample_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    sourcePackage,
    externalId,
    startAtMs,
    endAtMs,
    offsetMinutes,
    sourceModifiedAtMs,
    payloadJson,
    payloadSha256,
    importedAtMs,
    metricValue,
    sampleCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<HealthRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('source_package')) {
      context.handle(
        _sourcePackageMeta,
        sourcePackage.isAcceptableOrUnknown(
          data['source_package']!,
          _sourcePackageMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourcePackageMeta);
    }
    if (data.containsKey('external_id')) {
      context.handle(
        _externalIdMeta,
        externalId.isAcceptableOrUnknown(data['external_id']!, _externalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_externalIdMeta);
    }
    if (data.containsKey('start_at_ms')) {
      context.handle(
        _startAtMsMeta,
        startAtMs.isAcceptableOrUnknown(data['start_at_ms']!, _startAtMsMeta),
      );
    } else if (isInserting) {
      context.missing(_startAtMsMeta);
    }
    if (data.containsKey('end_at_ms')) {
      context.handle(
        _endAtMsMeta,
        endAtMs.isAcceptableOrUnknown(data['end_at_ms']!, _endAtMsMeta),
      );
    } else if (isInserting) {
      context.missing(_endAtMsMeta);
    }
    if (data.containsKey('offset_minutes')) {
      context.handle(
        _offsetMinutesMeta,
        offsetMinutes.isAcceptableOrUnknown(
          data['offset_minutes']!,
          _offsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_offsetMinutesMeta);
    }
    if (data.containsKey('source_modified_at_ms')) {
      context.handle(
        _sourceModifiedAtMsMeta,
        sourceModifiedAtMs.isAcceptableOrUnknown(
          data['source_modified_at_ms']!,
          _sourceModifiedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceModifiedAtMsMeta);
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
    if (data.containsKey('payload_sha256')) {
      context.handle(
        _payloadSha256Meta,
        payloadSha256.isAcceptableOrUnknown(
          data['payload_sha256']!,
          _payloadSha256Meta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadSha256Meta);
    }
    if (data.containsKey('imported_at_ms')) {
      context.handle(
        _importedAtMsMeta,
        importedAtMs.isAcceptableOrUnknown(
          data['imported_at_ms']!,
          _importedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_importedAtMsMeta);
    }
    if (data.containsKey('metric_value')) {
      context.handle(
        _metricValueMeta,
        metricValue.isAcceptableOrUnknown(
          data['metric_value']!,
          _metricValueMeta,
        ),
      );
    }
    if (data.containsKey('sample_count')) {
      context.handle(
        _sampleCountMeta,
        sampleCount.isAcceptableOrUnknown(
          data['sample_count']!,
          _sampleCountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HealthRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      sourcePackage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_package'],
      )!,
      externalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_id'],
      )!,
      startAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_at_ms'],
      )!,
      endAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_at_ms'],
      )!,
      offsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}offset_minutes'],
      )!,
      sourceModifiedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_modified_at_ms'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      payloadSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_sha256'],
      )!,
      importedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}imported_at_ms'],
      )!,
      metricValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}metric_value'],
      ),
      sampleCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sample_count'],
      )!,
    );
  }

  @override
  $HealthRecordsTable createAlias(String alias) {
    return $HealthRecordsTable(attachedDatabase, alias);
  }
}

class HealthRecord extends DataClass implements Insertable<HealthRecord> {
  final String id;
  final String kind;
  final String sourcePackage;
  final String externalId;
  final int startAtMs;
  final int endAtMs;
  final int offsetMinutes;
  final int sourceModifiedAtMs;
  final String payloadJson;
  final String payloadSha256;
  final int importedAtMs;
  final int? metricValue;
  final int sampleCount;
  const HealthRecord({
    required this.id,
    required this.kind,
    required this.sourcePackage,
    required this.externalId,
    required this.startAtMs,
    required this.endAtMs,
    required this.offsetMinutes,
    required this.sourceModifiedAtMs,
    required this.payloadJson,
    required this.payloadSha256,
    required this.importedAtMs,
    this.metricValue,
    required this.sampleCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['source_package'] = Variable<String>(sourcePackage);
    map['external_id'] = Variable<String>(externalId);
    map['start_at_ms'] = Variable<int>(startAtMs);
    map['end_at_ms'] = Variable<int>(endAtMs);
    map['offset_minutes'] = Variable<int>(offsetMinutes);
    map['source_modified_at_ms'] = Variable<int>(sourceModifiedAtMs);
    map['payload_json'] = Variable<String>(payloadJson);
    map['payload_sha256'] = Variable<String>(payloadSha256);
    map['imported_at_ms'] = Variable<int>(importedAtMs);
    if (!nullToAbsent || metricValue != null) {
      map['metric_value'] = Variable<int>(metricValue);
    }
    map['sample_count'] = Variable<int>(sampleCount);
    return map;
  }

  HealthRecordsCompanion toCompanion(bool nullToAbsent) {
    return HealthRecordsCompanion(
      id: Value(id),
      kind: Value(kind),
      sourcePackage: Value(sourcePackage),
      externalId: Value(externalId),
      startAtMs: Value(startAtMs),
      endAtMs: Value(endAtMs),
      offsetMinutes: Value(offsetMinutes),
      sourceModifiedAtMs: Value(sourceModifiedAtMs),
      payloadJson: Value(payloadJson),
      payloadSha256: Value(payloadSha256),
      importedAtMs: Value(importedAtMs),
      metricValue: metricValue == null && nullToAbsent
          ? const Value.absent()
          : Value(metricValue),
      sampleCount: Value(sampleCount),
    );
  }

  factory HealthRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthRecord(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      sourcePackage: serializer.fromJson<String>(json['sourcePackage']),
      externalId: serializer.fromJson<String>(json['externalId']),
      startAtMs: serializer.fromJson<int>(json['startAtMs']),
      endAtMs: serializer.fromJson<int>(json['endAtMs']),
      offsetMinutes: serializer.fromJson<int>(json['offsetMinutes']),
      sourceModifiedAtMs: serializer.fromJson<int>(json['sourceModifiedAtMs']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      payloadSha256: serializer.fromJson<String>(json['payloadSha256']),
      importedAtMs: serializer.fromJson<int>(json['importedAtMs']),
      metricValue: serializer.fromJson<int?>(json['metricValue']),
      sampleCount: serializer.fromJson<int>(json['sampleCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'sourcePackage': serializer.toJson<String>(sourcePackage),
      'externalId': serializer.toJson<String>(externalId),
      'startAtMs': serializer.toJson<int>(startAtMs),
      'endAtMs': serializer.toJson<int>(endAtMs),
      'offsetMinutes': serializer.toJson<int>(offsetMinutes),
      'sourceModifiedAtMs': serializer.toJson<int>(sourceModifiedAtMs),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'payloadSha256': serializer.toJson<String>(payloadSha256),
      'importedAtMs': serializer.toJson<int>(importedAtMs),
      'metricValue': serializer.toJson<int?>(metricValue),
      'sampleCount': serializer.toJson<int>(sampleCount),
    };
  }

  HealthRecord copyWith({
    String? id,
    String? kind,
    String? sourcePackage,
    String? externalId,
    int? startAtMs,
    int? endAtMs,
    int? offsetMinutes,
    int? sourceModifiedAtMs,
    String? payloadJson,
    String? payloadSha256,
    int? importedAtMs,
    Value<int?> metricValue = const Value.absent(),
    int? sampleCount,
  }) => HealthRecord(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    sourcePackage: sourcePackage ?? this.sourcePackage,
    externalId: externalId ?? this.externalId,
    startAtMs: startAtMs ?? this.startAtMs,
    endAtMs: endAtMs ?? this.endAtMs,
    offsetMinutes: offsetMinutes ?? this.offsetMinutes,
    sourceModifiedAtMs: sourceModifiedAtMs ?? this.sourceModifiedAtMs,
    payloadJson: payloadJson ?? this.payloadJson,
    payloadSha256: payloadSha256 ?? this.payloadSha256,
    importedAtMs: importedAtMs ?? this.importedAtMs,
    metricValue: metricValue.present ? metricValue.value : this.metricValue,
    sampleCount: sampleCount ?? this.sampleCount,
  );
  HealthRecord copyWithCompanion(HealthRecordsCompanion data) {
    return HealthRecord(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      sourcePackage: data.sourcePackage.present
          ? data.sourcePackage.value
          : this.sourcePackage,
      externalId: data.externalId.present
          ? data.externalId.value
          : this.externalId,
      startAtMs: data.startAtMs.present ? data.startAtMs.value : this.startAtMs,
      endAtMs: data.endAtMs.present ? data.endAtMs.value : this.endAtMs,
      offsetMinutes: data.offsetMinutes.present
          ? data.offsetMinutes.value
          : this.offsetMinutes,
      sourceModifiedAtMs: data.sourceModifiedAtMs.present
          ? data.sourceModifiedAtMs.value
          : this.sourceModifiedAtMs,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      payloadSha256: data.payloadSha256.present
          ? data.payloadSha256.value
          : this.payloadSha256,
      importedAtMs: data.importedAtMs.present
          ? data.importedAtMs.value
          : this.importedAtMs,
      metricValue: data.metricValue.present
          ? data.metricValue.value
          : this.metricValue,
      sampleCount: data.sampleCount.present
          ? data.sampleCount.value
          : this.sampleCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthRecord(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('sourcePackage: $sourcePackage, ')
          ..write('externalId: $externalId, ')
          ..write('startAtMs: $startAtMs, ')
          ..write('endAtMs: $endAtMs, ')
          ..write('offsetMinutes: $offsetMinutes, ')
          ..write('sourceModifiedAtMs: $sourceModifiedAtMs, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('payloadSha256: $payloadSha256, ')
          ..write('importedAtMs: $importedAtMs, ')
          ..write('metricValue: $metricValue, ')
          ..write('sampleCount: $sampleCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    sourcePackage,
    externalId,
    startAtMs,
    endAtMs,
    offsetMinutes,
    sourceModifiedAtMs,
    payloadJson,
    payloadSha256,
    importedAtMs,
    metricValue,
    sampleCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthRecord &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.sourcePackage == this.sourcePackage &&
          other.externalId == this.externalId &&
          other.startAtMs == this.startAtMs &&
          other.endAtMs == this.endAtMs &&
          other.offsetMinutes == this.offsetMinutes &&
          other.sourceModifiedAtMs == this.sourceModifiedAtMs &&
          other.payloadJson == this.payloadJson &&
          other.payloadSha256 == this.payloadSha256 &&
          other.importedAtMs == this.importedAtMs &&
          other.metricValue == this.metricValue &&
          other.sampleCount == this.sampleCount);
}

class HealthRecordsCompanion extends UpdateCompanion<HealthRecord> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> sourcePackage;
  final Value<String> externalId;
  final Value<int> startAtMs;
  final Value<int> endAtMs;
  final Value<int> offsetMinutes;
  final Value<int> sourceModifiedAtMs;
  final Value<String> payloadJson;
  final Value<String> payloadSha256;
  final Value<int> importedAtMs;
  final Value<int?> metricValue;
  final Value<int> sampleCount;
  final Value<int> rowid;
  const HealthRecordsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.sourcePackage = const Value.absent(),
    this.externalId = const Value.absent(),
    this.startAtMs = const Value.absent(),
    this.endAtMs = const Value.absent(),
    this.offsetMinutes = const Value.absent(),
    this.sourceModifiedAtMs = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.payloadSha256 = const Value.absent(),
    this.importedAtMs = const Value.absent(),
    this.metricValue = const Value.absent(),
    this.sampleCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HealthRecordsCompanion.insert({
    required String id,
    required String kind,
    required String sourcePackage,
    required String externalId,
    required int startAtMs,
    required int endAtMs,
    required int offsetMinutes,
    required int sourceModifiedAtMs,
    required String payloadJson,
    required String payloadSha256,
    required int importedAtMs,
    this.metricValue = const Value.absent(),
    this.sampleCount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       sourcePackage = Value(sourcePackage),
       externalId = Value(externalId),
       startAtMs = Value(startAtMs),
       endAtMs = Value(endAtMs),
       offsetMinutes = Value(offsetMinutes),
       sourceModifiedAtMs = Value(sourceModifiedAtMs),
       payloadJson = Value(payloadJson),
       payloadSha256 = Value(payloadSha256),
       importedAtMs = Value(importedAtMs);
  static Insertable<HealthRecord> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? sourcePackage,
    Expression<String>? externalId,
    Expression<int>? startAtMs,
    Expression<int>? endAtMs,
    Expression<int>? offsetMinutes,
    Expression<int>? sourceModifiedAtMs,
    Expression<String>? payloadJson,
    Expression<String>? payloadSha256,
    Expression<int>? importedAtMs,
    Expression<int>? metricValue,
    Expression<int>? sampleCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (sourcePackage != null) 'source_package': sourcePackage,
      if (externalId != null) 'external_id': externalId,
      if (startAtMs != null) 'start_at_ms': startAtMs,
      if (endAtMs != null) 'end_at_ms': endAtMs,
      if (offsetMinutes != null) 'offset_minutes': offsetMinutes,
      if (sourceModifiedAtMs != null)
        'source_modified_at_ms': sourceModifiedAtMs,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (payloadSha256 != null) 'payload_sha256': payloadSha256,
      if (importedAtMs != null) 'imported_at_ms': importedAtMs,
      if (metricValue != null) 'metric_value': metricValue,
      if (sampleCount != null) 'sample_count': sampleCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HealthRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? sourcePackage,
    Value<String>? externalId,
    Value<int>? startAtMs,
    Value<int>? endAtMs,
    Value<int>? offsetMinutes,
    Value<int>? sourceModifiedAtMs,
    Value<String>? payloadJson,
    Value<String>? payloadSha256,
    Value<int>? importedAtMs,
    Value<int?>? metricValue,
    Value<int>? sampleCount,
    Value<int>? rowid,
  }) {
    return HealthRecordsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      sourcePackage: sourcePackage ?? this.sourcePackage,
      externalId: externalId ?? this.externalId,
      startAtMs: startAtMs ?? this.startAtMs,
      endAtMs: endAtMs ?? this.endAtMs,
      offsetMinutes: offsetMinutes ?? this.offsetMinutes,
      sourceModifiedAtMs: sourceModifiedAtMs ?? this.sourceModifiedAtMs,
      payloadJson: payloadJson ?? this.payloadJson,
      payloadSha256: payloadSha256 ?? this.payloadSha256,
      importedAtMs: importedAtMs ?? this.importedAtMs,
      metricValue: metricValue ?? this.metricValue,
      sampleCount: sampleCount ?? this.sampleCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (sourcePackage.present) {
      map['source_package'] = Variable<String>(sourcePackage.value);
    }
    if (externalId.present) {
      map['external_id'] = Variable<String>(externalId.value);
    }
    if (startAtMs.present) {
      map['start_at_ms'] = Variable<int>(startAtMs.value);
    }
    if (endAtMs.present) {
      map['end_at_ms'] = Variable<int>(endAtMs.value);
    }
    if (offsetMinutes.present) {
      map['offset_minutes'] = Variable<int>(offsetMinutes.value);
    }
    if (sourceModifiedAtMs.present) {
      map['source_modified_at_ms'] = Variable<int>(sourceModifiedAtMs.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (payloadSha256.present) {
      map['payload_sha256'] = Variable<String>(payloadSha256.value);
    }
    if (importedAtMs.present) {
      map['imported_at_ms'] = Variable<int>(importedAtMs.value);
    }
    if (metricValue.present) {
      map['metric_value'] = Variable<int>(metricValue.value);
    }
    if (sampleCount.present) {
      map['sample_count'] = Variable<int>(sampleCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthRecordsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('sourcePackage: $sourcePackage, ')
          ..write('externalId: $externalId, ')
          ..write('startAtMs: $startAtMs, ')
          ..write('endAtMs: $endAtMs, ')
          ..write('offsetMinutes: $offsetMinutes, ')
          ..write('sourceModifiedAtMs: $sourceModifiedAtMs, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('payloadSha256: $payloadSha256, ')
          ..write('importedAtMs: $importedAtMs, ')
          ..write('metricValue: $metricValue, ')
          ..write('sampleCount: $sampleCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HealthImportJobsTable extends HealthImportJobs
    with TableInfo<$HealthImportJobsTable, HealthImportJob> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthImportJobsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _startedAtMsMeta = const VerificationMeta(
    'startedAtMs',
  );
  @override
  late final GeneratedColumn<int> startedAtMs = GeneratedColumn<int>(
    'started_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishedAtMsMeta = const VerificationMeta(
    'finishedAtMs',
  );
  @override
  late final GeneratedColumn<int> finishedAtMs = GeneratedColumn<int>(
    'finished_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _requestJsonMeta = const VerificationMeta(
    'requestJson',
  );
  @override
  late final GeneratedColumn<String> requestJson = GeneratedColumn<String>(
    'request_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryJsonMeta = const VerificationMeta(
    'summaryJson',
  );
  @override
  late final GeneratedColumn<String> summaryJson = GeneratedColumn<String>(
    'summary_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    state,
    startedAtMs,
    finishedAtMs,
    requestJson,
    summaryJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_import_jobs';
  @override
  VerificationContext validateIntegrity(
    Insertable<HealthImportJob> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('started_at_ms')) {
      context.handle(
        _startedAtMsMeta,
        startedAtMs.isAcceptableOrUnknown(
          data['started_at_ms']!,
          _startedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startedAtMsMeta);
    }
    if (data.containsKey('finished_at_ms')) {
      context.handle(
        _finishedAtMsMeta,
        finishedAtMs.isAcceptableOrUnknown(
          data['finished_at_ms']!,
          _finishedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('request_json')) {
      context.handle(
        _requestJsonMeta,
        requestJson.isAcceptableOrUnknown(
          data['request_json']!,
          _requestJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requestJsonMeta);
    }
    if (data.containsKey('summary_json')) {
      context.handle(
        _summaryJsonMeta,
        summaryJson.isAcceptableOrUnknown(
          data['summary_json']!,
          _summaryJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HealthImportJob map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthImportJob(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      startedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at_ms'],
      )!,
      finishedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}finished_at_ms'],
      ),
      requestJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}request_json'],
      )!,
      summaryJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary_json'],
      ),
    );
  }

  @override
  $HealthImportJobsTable createAlias(String alias) {
    return $HealthImportJobsTable(attachedDatabase, alias);
  }
}

class HealthImportJob extends DataClass implements Insertable<HealthImportJob> {
  final String id;
  final String state;
  final int startedAtMs;
  final int? finishedAtMs;
  final String requestJson;
  final String? summaryJson;
  const HealthImportJob({
    required this.id,
    required this.state,
    required this.startedAtMs,
    this.finishedAtMs,
    required this.requestJson,
    this.summaryJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['state'] = Variable<String>(state);
    map['started_at_ms'] = Variable<int>(startedAtMs);
    if (!nullToAbsent || finishedAtMs != null) {
      map['finished_at_ms'] = Variable<int>(finishedAtMs);
    }
    map['request_json'] = Variable<String>(requestJson);
    if (!nullToAbsent || summaryJson != null) {
      map['summary_json'] = Variable<String>(summaryJson);
    }
    return map;
  }

  HealthImportJobsCompanion toCompanion(bool nullToAbsent) {
    return HealthImportJobsCompanion(
      id: Value(id),
      state: Value(state),
      startedAtMs: Value(startedAtMs),
      finishedAtMs: finishedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAtMs),
      requestJson: Value(requestJson),
      summaryJson: summaryJson == null && nullToAbsent
          ? const Value.absent()
          : Value(summaryJson),
    );
  }

  factory HealthImportJob.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthImportJob(
      id: serializer.fromJson<String>(json['id']),
      state: serializer.fromJson<String>(json['state']),
      startedAtMs: serializer.fromJson<int>(json['startedAtMs']),
      finishedAtMs: serializer.fromJson<int?>(json['finishedAtMs']),
      requestJson: serializer.fromJson<String>(json['requestJson']),
      summaryJson: serializer.fromJson<String?>(json['summaryJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'state': serializer.toJson<String>(state),
      'startedAtMs': serializer.toJson<int>(startedAtMs),
      'finishedAtMs': serializer.toJson<int?>(finishedAtMs),
      'requestJson': serializer.toJson<String>(requestJson),
      'summaryJson': serializer.toJson<String?>(summaryJson),
    };
  }

  HealthImportJob copyWith({
    String? id,
    String? state,
    int? startedAtMs,
    Value<int?> finishedAtMs = const Value.absent(),
    String? requestJson,
    Value<String?> summaryJson = const Value.absent(),
  }) => HealthImportJob(
    id: id ?? this.id,
    state: state ?? this.state,
    startedAtMs: startedAtMs ?? this.startedAtMs,
    finishedAtMs: finishedAtMs.present ? finishedAtMs.value : this.finishedAtMs,
    requestJson: requestJson ?? this.requestJson,
    summaryJson: summaryJson.present ? summaryJson.value : this.summaryJson,
  );
  HealthImportJob copyWithCompanion(HealthImportJobsCompanion data) {
    return HealthImportJob(
      id: data.id.present ? data.id.value : this.id,
      state: data.state.present ? data.state.value : this.state,
      startedAtMs: data.startedAtMs.present
          ? data.startedAtMs.value
          : this.startedAtMs,
      finishedAtMs: data.finishedAtMs.present
          ? data.finishedAtMs.value
          : this.finishedAtMs,
      requestJson: data.requestJson.present
          ? data.requestJson.value
          : this.requestJson,
      summaryJson: data.summaryJson.present
          ? data.summaryJson.value
          : this.summaryJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthImportJob(')
          ..write('id: $id, ')
          ..write('state: $state, ')
          ..write('startedAtMs: $startedAtMs, ')
          ..write('finishedAtMs: $finishedAtMs, ')
          ..write('requestJson: $requestJson, ')
          ..write('summaryJson: $summaryJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    state,
    startedAtMs,
    finishedAtMs,
    requestJson,
    summaryJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthImportJob &&
          other.id == this.id &&
          other.state == this.state &&
          other.startedAtMs == this.startedAtMs &&
          other.finishedAtMs == this.finishedAtMs &&
          other.requestJson == this.requestJson &&
          other.summaryJson == this.summaryJson);
}

class HealthImportJobsCompanion extends UpdateCompanion<HealthImportJob> {
  final Value<String> id;
  final Value<String> state;
  final Value<int> startedAtMs;
  final Value<int?> finishedAtMs;
  final Value<String> requestJson;
  final Value<String?> summaryJson;
  final Value<int> rowid;
  const HealthImportJobsCompanion({
    this.id = const Value.absent(),
    this.state = const Value.absent(),
    this.startedAtMs = const Value.absent(),
    this.finishedAtMs = const Value.absent(),
    this.requestJson = const Value.absent(),
    this.summaryJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HealthImportJobsCompanion.insert({
    required String id,
    required String state,
    required int startedAtMs,
    this.finishedAtMs = const Value.absent(),
    required String requestJson,
    this.summaryJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       state = Value(state),
       startedAtMs = Value(startedAtMs),
       requestJson = Value(requestJson);
  static Insertable<HealthImportJob> custom({
    Expression<String>? id,
    Expression<String>? state,
    Expression<int>? startedAtMs,
    Expression<int>? finishedAtMs,
    Expression<String>? requestJson,
    Expression<String>? summaryJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (state != null) 'state': state,
      if (startedAtMs != null) 'started_at_ms': startedAtMs,
      if (finishedAtMs != null) 'finished_at_ms': finishedAtMs,
      if (requestJson != null) 'request_json': requestJson,
      if (summaryJson != null) 'summary_json': summaryJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HealthImportJobsCompanion copyWith({
    Value<String>? id,
    Value<String>? state,
    Value<int>? startedAtMs,
    Value<int?>? finishedAtMs,
    Value<String>? requestJson,
    Value<String?>? summaryJson,
    Value<int>? rowid,
  }) {
    return HealthImportJobsCompanion(
      id: id ?? this.id,
      state: state ?? this.state,
      startedAtMs: startedAtMs ?? this.startedAtMs,
      finishedAtMs: finishedAtMs ?? this.finishedAtMs,
      requestJson: requestJson ?? this.requestJson,
      summaryJson: summaryJson ?? this.summaryJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (startedAtMs.present) {
      map['started_at_ms'] = Variable<int>(startedAtMs.value);
    }
    if (finishedAtMs.present) {
      map['finished_at_ms'] = Variable<int>(finishedAtMs.value);
    }
    if (requestJson.present) {
      map['request_json'] = Variable<String>(requestJson.value);
    }
    if (summaryJson.present) {
      map['summary_json'] = Variable<String>(summaryJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthImportJobsCompanion(')
          ..write('id: $id, ')
          ..write('state: $state, ')
          ..write('startedAtMs: $startedAtMs, ')
          ..write('finishedAtMs: $finishedAtMs, ')
          ..write('requestJson: $requestJson, ')
          ..write('summaryJson: $summaryJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HealthImportStagingTable extends HealthImportStaging
    with TableInfo<$HealthImportStagingTable, HealthImportStagingData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthImportStagingTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _jobIdMeta = const VerificationMeta('jobId');
  @override
  late final GeneratedColumn<String> jobId = GeneratedColumn<String>(
    'job_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES health_import_jobs (id)',
    ),
  );
  static const VerificationMeta _recordIdMeta = const VerificationMeta(
    'recordId',
  );
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _envelopeJsonMeta = const VerificationMeta(
    'envelopeJson',
  );
  @override
  late final GeneratedColumn<String> envelopeJson = GeneratedColumn<String>(
    'envelope_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [jobId, recordId, envelopeJson];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_import_staging';
  @override
  VerificationContext validateIntegrity(
    Insertable<HealthImportStagingData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('job_id')) {
      context.handle(
        _jobIdMeta,
        jobId.isAcceptableOrUnknown(data['job_id']!, _jobIdMeta),
      );
    } else if (isInserting) {
      context.missing(_jobIdMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('envelope_json')) {
      context.handle(
        _envelopeJsonMeta,
        envelopeJson.isAcceptableOrUnknown(
          data['envelope_json']!,
          _envelopeJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_envelopeJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {jobId, recordId};
  @override
  HealthImportStagingData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthImportStagingData(
      jobId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job_id'],
      )!,
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      envelopeJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}envelope_json'],
      )!,
    );
  }

  @override
  $HealthImportStagingTable createAlias(String alias) {
    return $HealthImportStagingTable(attachedDatabase, alias);
  }
}

class HealthImportStagingData extends DataClass
    implements Insertable<HealthImportStagingData> {
  final String jobId;
  final String recordId;
  final String envelopeJson;
  const HealthImportStagingData({
    required this.jobId,
    required this.recordId,
    required this.envelopeJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['job_id'] = Variable<String>(jobId);
    map['record_id'] = Variable<String>(recordId);
    map['envelope_json'] = Variable<String>(envelopeJson);
    return map;
  }

  HealthImportStagingCompanion toCompanion(bool nullToAbsent) {
    return HealthImportStagingCompanion(
      jobId: Value(jobId),
      recordId: Value(recordId),
      envelopeJson: Value(envelopeJson),
    );
  }

  factory HealthImportStagingData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthImportStagingData(
      jobId: serializer.fromJson<String>(json['jobId']),
      recordId: serializer.fromJson<String>(json['recordId']),
      envelopeJson: serializer.fromJson<String>(json['envelopeJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'jobId': serializer.toJson<String>(jobId),
      'recordId': serializer.toJson<String>(recordId),
      'envelopeJson': serializer.toJson<String>(envelopeJson),
    };
  }

  HealthImportStagingData copyWith({
    String? jobId,
    String? recordId,
    String? envelopeJson,
  }) => HealthImportStagingData(
    jobId: jobId ?? this.jobId,
    recordId: recordId ?? this.recordId,
    envelopeJson: envelopeJson ?? this.envelopeJson,
  );
  HealthImportStagingData copyWithCompanion(HealthImportStagingCompanion data) {
    return HealthImportStagingData(
      jobId: data.jobId.present ? data.jobId.value : this.jobId,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      envelopeJson: data.envelopeJson.present
          ? data.envelopeJson.value
          : this.envelopeJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthImportStagingData(')
          ..write('jobId: $jobId, ')
          ..write('recordId: $recordId, ')
          ..write('envelopeJson: $envelopeJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(jobId, recordId, envelopeJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthImportStagingData &&
          other.jobId == this.jobId &&
          other.recordId == this.recordId &&
          other.envelopeJson == this.envelopeJson);
}

class HealthImportStagingCompanion
    extends UpdateCompanion<HealthImportStagingData> {
  final Value<String> jobId;
  final Value<String> recordId;
  final Value<String> envelopeJson;
  final Value<int> rowid;
  const HealthImportStagingCompanion({
    this.jobId = const Value.absent(),
    this.recordId = const Value.absent(),
    this.envelopeJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HealthImportStagingCompanion.insert({
    required String jobId,
    required String recordId,
    required String envelopeJson,
    this.rowid = const Value.absent(),
  }) : jobId = Value(jobId),
       recordId = Value(recordId),
       envelopeJson = Value(envelopeJson);
  static Insertable<HealthImportStagingData> custom({
    Expression<String>? jobId,
    Expression<String>? recordId,
    Expression<String>? envelopeJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (jobId != null) 'job_id': jobId,
      if (recordId != null) 'record_id': recordId,
      if (envelopeJson != null) 'envelope_json': envelopeJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HealthImportStagingCompanion copyWith({
    Value<String>? jobId,
    Value<String>? recordId,
    Value<String>? envelopeJson,
    Value<int>? rowid,
  }) {
    return HealthImportStagingCompanion(
      jobId: jobId ?? this.jobId,
      recordId: recordId ?? this.recordId,
      envelopeJson: envelopeJson ?? this.envelopeJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (jobId.present) {
      map['job_id'] = Variable<String>(jobId.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (envelopeJson.present) {
      map['envelope_json'] = Variable<String>(envelopeJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthImportStagingCompanion(')
          ..write('jobId: $jobId, ')
          ..write('recordId: $recordId, ')
          ..write('envelopeJson: $envelopeJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HealthHeartSamplesTable extends HealthHeartSamples
    with TableInfo<$HealthHeartSamplesTable, HealthHeartSample> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthHeartSamplesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _recordIdMeta = const VerificationMeta(
    'recordId',
  );
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES health_records (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _measuredAtMsMeta = const VerificationMeta(
    'measuredAtMs',
  );
  @override
  late final GeneratedColumn<int> measuredAtMs = GeneratedColumn<int>(
    'measured_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bpmMeta = const VerificationMeta('bpm');
  @override
  late final GeneratedColumn<int> bpm = GeneratedColumn<int>(
    'bpm',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [recordId, position, measuredAtMs, bpm];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_heart_samples';
  @override
  VerificationContext validateIntegrity(
    Insertable<HealthHeartSample> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('measured_at_ms')) {
      context.handle(
        _measuredAtMsMeta,
        measuredAtMs.isAcceptableOrUnknown(
          data['measured_at_ms']!,
          _measuredAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_measuredAtMsMeta);
    }
    if (data.containsKey('bpm')) {
      context.handle(
        _bpmMeta,
        bpm.isAcceptableOrUnknown(data['bpm']!, _bpmMeta),
      );
    } else if (isInserting) {
      context.missing(_bpmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {recordId, position};
  @override
  HealthHeartSample map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthHeartSample(
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      measuredAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}measured_at_ms'],
      )!,
      bpm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bpm'],
      )!,
    );
  }

  @override
  $HealthHeartSamplesTable createAlias(String alias) {
    return $HealthHeartSamplesTable(attachedDatabase, alias);
  }
}

class HealthHeartSample extends DataClass
    implements Insertable<HealthHeartSample> {
  final String recordId;
  final int position;
  final int measuredAtMs;
  final int bpm;
  const HealthHeartSample({
    required this.recordId,
    required this.position,
    required this.measuredAtMs,
    required this.bpm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['record_id'] = Variable<String>(recordId);
    map['position'] = Variable<int>(position);
    map['measured_at_ms'] = Variable<int>(measuredAtMs);
    map['bpm'] = Variable<int>(bpm);
    return map;
  }

  HealthHeartSamplesCompanion toCompanion(bool nullToAbsent) {
    return HealthHeartSamplesCompanion(
      recordId: Value(recordId),
      position: Value(position),
      measuredAtMs: Value(measuredAtMs),
      bpm: Value(bpm),
    );
  }

  factory HealthHeartSample.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthHeartSample(
      recordId: serializer.fromJson<String>(json['recordId']),
      position: serializer.fromJson<int>(json['position']),
      measuredAtMs: serializer.fromJson<int>(json['measuredAtMs']),
      bpm: serializer.fromJson<int>(json['bpm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'recordId': serializer.toJson<String>(recordId),
      'position': serializer.toJson<int>(position),
      'measuredAtMs': serializer.toJson<int>(measuredAtMs),
      'bpm': serializer.toJson<int>(bpm),
    };
  }

  HealthHeartSample copyWith({
    String? recordId,
    int? position,
    int? measuredAtMs,
    int? bpm,
  }) => HealthHeartSample(
    recordId: recordId ?? this.recordId,
    position: position ?? this.position,
    measuredAtMs: measuredAtMs ?? this.measuredAtMs,
    bpm: bpm ?? this.bpm,
  );
  HealthHeartSample copyWithCompanion(HealthHeartSamplesCompanion data) {
    return HealthHeartSample(
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      position: data.position.present ? data.position.value : this.position,
      measuredAtMs: data.measuredAtMs.present
          ? data.measuredAtMs.value
          : this.measuredAtMs,
      bpm: data.bpm.present ? data.bpm.value : this.bpm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthHeartSample(')
          ..write('recordId: $recordId, ')
          ..write('position: $position, ')
          ..write('measuredAtMs: $measuredAtMs, ')
          ..write('bpm: $bpm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(recordId, position, measuredAtMs, bpm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthHeartSample &&
          other.recordId == this.recordId &&
          other.position == this.position &&
          other.measuredAtMs == this.measuredAtMs &&
          other.bpm == this.bpm);
}

class HealthHeartSamplesCompanion extends UpdateCompanion<HealthHeartSample> {
  final Value<String> recordId;
  final Value<int> position;
  final Value<int> measuredAtMs;
  final Value<int> bpm;
  final Value<int> rowid;
  const HealthHeartSamplesCompanion({
    this.recordId = const Value.absent(),
    this.position = const Value.absent(),
    this.measuredAtMs = const Value.absent(),
    this.bpm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HealthHeartSamplesCompanion.insert({
    required String recordId,
    required int position,
    required int measuredAtMs,
    required int bpm,
    this.rowid = const Value.absent(),
  }) : recordId = Value(recordId),
       position = Value(position),
       measuredAtMs = Value(measuredAtMs),
       bpm = Value(bpm);
  static Insertable<HealthHeartSample> custom({
    Expression<String>? recordId,
    Expression<int>? position,
    Expression<int>? measuredAtMs,
    Expression<int>? bpm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (recordId != null) 'record_id': recordId,
      if (position != null) 'position': position,
      if (measuredAtMs != null) 'measured_at_ms': measuredAtMs,
      if (bpm != null) 'bpm': bpm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HealthHeartSamplesCompanion copyWith({
    Value<String>? recordId,
    Value<int>? position,
    Value<int>? measuredAtMs,
    Value<int>? bpm,
    Value<int>? rowid,
  }) {
    return HealthHeartSamplesCompanion(
      recordId: recordId ?? this.recordId,
      position: position ?? this.position,
      measuredAtMs: measuredAtMs ?? this.measuredAtMs,
      bpm: bpm ?? this.bpm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (measuredAtMs.present) {
      map['measured_at_ms'] = Variable<int>(measuredAtMs.value);
    }
    if (bpm.present) {
      map['bpm'] = Variable<int>(bpm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthHeartSamplesCompanion(')
          ..write('recordId: $recordId, ')
          ..write('position: $position, ')
          ..write('measuredAtMs: $measuredAtMs, ')
          ..write('bpm: $bpm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PersonalPreferencesTable extends PersonalPreferences
    with TableInfo<$PersonalPreferencesTable, PersonalPreferencesRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonalPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _singletonMeta = const VerificationMeta(
    'singleton',
  );
  @override
  late final GeneratedColumn<int> singleton = GeneratedColumn<int>(
    'singleton',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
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
  static const VerificationMeta _goalMeta = const VerificationMeta('goal');
  @override
  late final GeneratedColumn<String> goal = GeneratedColumn<String>(
    'goal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightMmMeta = const VerificationMeta(
    'heightMm',
  );
  @override
  late final GeneratedColumn<int> heightMm = GeneratedColumn<int>(
    'height_mm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weeklyWorkoutsMeta = const VerificationMeta(
    'weeklyWorkouts',
  );
  @override
  late final GeneratedColumn<int> weeklyWorkouts = GeneratedColumn<int>(
    'weekly_workouts',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dailyKcalMeta = const VerificationMeta(
    'dailyKcal',
  );
  @override
  late final GeneratedColumn<int> dailyKcal = GeneratedColumn<int>(
    'daily_kcal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sleepTargetMinutesMeta =
      const VerificationMeta('sleepTargetMinutes');
  @override
  late final GeneratedColumn<int> sleepTargetMinutes = GeneratedColumn<int>(
    'sleep_target_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultFocusMeta = const VerificationMeta(
    'defaultFocus',
  );
  @override
  late final GeneratedColumn<String> defaultFocus = GeneratedColumn<String>(
    'default_focus',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statsDaysMeta = const VerificationMeta(
    'statsDays',
  );
  @override
  late final GeneratedColumn<int> statsDays = GeneratedColumn<int>(
    'stats_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    singleton,
    name,
    goal,
    heightMm,
    weeklyWorkouts,
    dailyKcal,
    sleepTargetMinutes,
    defaultFocus,
    statsDays,
    createdAtMs,
    updatedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'personal_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonalPreferencesRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('singleton')) {
      context.handle(
        _singletonMeta,
        singleton.isAcceptableOrUnknown(data['singleton']!, _singletonMeta),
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
    if (data.containsKey('goal')) {
      context.handle(
        _goalMeta,
        goal.isAcceptableOrUnknown(data['goal']!, _goalMeta),
      );
    } else if (isInserting) {
      context.missing(_goalMeta);
    }
    if (data.containsKey('height_mm')) {
      context.handle(
        _heightMmMeta,
        heightMm.isAcceptableOrUnknown(data['height_mm']!, _heightMmMeta),
      );
    }
    if (data.containsKey('weekly_workouts')) {
      context.handle(
        _weeklyWorkoutsMeta,
        weeklyWorkouts.isAcceptableOrUnknown(
          data['weekly_workouts']!,
          _weeklyWorkoutsMeta,
        ),
      );
    }
    if (data.containsKey('daily_kcal')) {
      context.handle(
        _dailyKcalMeta,
        dailyKcal.isAcceptableOrUnknown(data['daily_kcal']!, _dailyKcalMeta),
      );
    }
    if (data.containsKey('sleep_target_minutes')) {
      context.handle(
        _sleepTargetMinutesMeta,
        sleepTargetMinutes.isAcceptableOrUnknown(
          data['sleep_target_minutes']!,
          _sleepTargetMinutesMeta,
        ),
      );
    }
    if (data.containsKey('default_focus')) {
      context.handle(
        _defaultFocusMeta,
        defaultFocus.isAcceptableOrUnknown(
          data['default_focus']!,
          _defaultFocusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_defaultFocusMeta);
    }
    if (data.containsKey('stats_days')) {
      context.handle(
        _statsDaysMeta,
        statsDays.isAcceptableOrUnknown(data['stats_days']!, _statsDaysMeta),
      );
    } else if (isInserting) {
      context.missing(_statsDaysMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PersonalPreferencesRecord map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonalPreferencesRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      singleton: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}singleton'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      goal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal'],
      )!,
      heightMm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height_mm'],
      ),
      weeklyWorkouts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekly_workouts'],
      ),
      dailyKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_kcal'],
      ),
      sleepTargetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sleep_target_minutes'],
      ),
      defaultFocus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_focus'],
      )!,
      statsDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stats_days'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
    );
  }

  @override
  $PersonalPreferencesTable createAlias(String alias) {
    return $PersonalPreferencesTable(attachedDatabase, alias);
  }
}

class PersonalPreferencesRecord extends DataClass
    implements Insertable<PersonalPreferencesRecord> {
  final String id;
  final int singleton;
  final String name;
  final String goal;
  final int? heightMm;
  final int? weeklyWorkouts;
  final int? dailyKcal;
  final int? sleepTargetMinutes;
  final String defaultFocus;
  final int statsDays;
  final int createdAtMs;
  final int updatedAtMs;
  const PersonalPreferencesRecord({
    required this.id,
    required this.singleton,
    required this.name,
    required this.goal,
    this.heightMm,
    this.weeklyWorkouts,
    this.dailyKcal,
    this.sleepTargetMinutes,
    required this.defaultFocus,
    required this.statsDays,
    required this.createdAtMs,
    required this.updatedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['singleton'] = Variable<int>(singleton);
    map['name'] = Variable<String>(name);
    map['goal'] = Variable<String>(goal);
    if (!nullToAbsent || heightMm != null) {
      map['height_mm'] = Variable<int>(heightMm);
    }
    if (!nullToAbsent || weeklyWorkouts != null) {
      map['weekly_workouts'] = Variable<int>(weeklyWorkouts);
    }
    if (!nullToAbsent || dailyKcal != null) {
      map['daily_kcal'] = Variable<int>(dailyKcal);
    }
    if (!nullToAbsent || sleepTargetMinutes != null) {
      map['sleep_target_minutes'] = Variable<int>(sleepTargetMinutes);
    }
    map['default_focus'] = Variable<String>(defaultFocus);
    map['stats_days'] = Variable<int>(statsDays);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  PersonalPreferencesCompanion toCompanion(bool nullToAbsent) {
    return PersonalPreferencesCompanion(
      id: Value(id),
      singleton: Value(singleton),
      name: Value(name),
      goal: Value(goal),
      heightMm: heightMm == null && nullToAbsent
          ? const Value.absent()
          : Value(heightMm),
      weeklyWorkouts: weeklyWorkouts == null && nullToAbsent
          ? const Value.absent()
          : Value(weeklyWorkouts),
      dailyKcal: dailyKcal == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyKcal),
      sleepTargetMinutes: sleepTargetMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(sleepTargetMinutes),
      defaultFocus: Value(defaultFocus),
      statsDays: Value(statsDays),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory PersonalPreferencesRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonalPreferencesRecord(
      id: serializer.fromJson<String>(json['id']),
      singleton: serializer.fromJson<int>(json['singleton']),
      name: serializer.fromJson<String>(json['name']),
      goal: serializer.fromJson<String>(json['goal']),
      heightMm: serializer.fromJson<int?>(json['heightMm']),
      weeklyWorkouts: serializer.fromJson<int?>(json['weeklyWorkouts']),
      dailyKcal: serializer.fromJson<int?>(json['dailyKcal']),
      sleepTargetMinutes: serializer.fromJson<int?>(json['sleepTargetMinutes']),
      defaultFocus: serializer.fromJson<String>(json['defaultFocus']),
      statsDays: serializer.fromJson<int>(json['statsDays']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'singleton': serializer.toJson<int>(singleton),
      'name': serializer.toJson<String>(name),
      'goal': serializer.toJson<String>(goal),
      'heightMm': serializer.toJson<int?>(heightMm),
      'weeklyWorkouts': serializer.toJson<int?>(weeklyWorkouts),
      'dailyKcal': serializer.toJson<int?>(dailyKcal),
      'sleepTargetMinutes': serializer.toJson<int?>(sleepTargetMinutes),
      'defaultFocus': serializer.toJson<String>(defaultFocus),
      'statsDays': serializer.toJson<int>(statsDays),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  PersonalPreferencesRecord copyWith({
    String? id,
    int? singleton,
    String? name,
    String? goal,
    Value<int?> heightMm = const Value.absent(),
    Value<int?> weeklyWorkouts = const Value.absent(),
    Value<int?> dailyKcal = const Value.absent(),
    Value<int?> sleepTargetMinutes = const Value.absent(),
    String? defaultFocus,
    int? statsDays,
    int? createdAtMs,
    int? updatedAtMs,
  }) => PersonalPreferencesRecord(
    id: id ?? this.id,
    singleton: singleton ?? this.singleton,
    name: name ?? this.name,
    goal: goal ?? this.goal,
    heightMm: heightMm.present ? heightMm.value : this.heightMm,
    weeklyWorkouts: weeklyWorkouts.present
        ? weeklyWorkouts.value
        : this.weeklyWorkouts,
    dailyKcal: dailyKcal.present ? dailyKcal.value : this.dailyKcal,
    sleepTargetMinutes: sleepTargetMinutes.present
        ? sleepTargetMinutes.value
        : this.sleepTargetMinutes,
    defaultFocus: defaultFocus ?? this.defaultFocus,
    statsDays: statsDays ?? this.statsDays,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
  );
  PersonalPreferencesRecord copyWithCompanion(
    PersonalPreferencesCompanion data,
  ) {
    return PersonalPreferencesRecord(
      id: data.id.present ? data.id.value : this.id,
      singleton: data.singleton.present ? data.singleton.value : this.singleton,
      name: data.name.present ? data.name.value : this.name,
      goal: data.goal.present ? data.goal.value : this.goal,
      heightMm: data.heightMm.present ? data.heightMm.value : this.heightMm,
      weeklyWorkouts: data.weeklyWorkouts.present
          ? data.weeklyWorkouts.value
          : this.weeklyWorkouts,
      dailyKcal: data.dailyKcal.present ? data.dailyKcal.value : this.dailyKcal,
      sleepTargetMinutes: data.sleepTargetMinutes.present
          ? data.sleepTargetMinutes.value
          : this.sleepTargetMinutes,
      defaultFocus: data.defaultFocus.present
          ? data.defaultFocus.value
          : this.defaultFocus,
      statsDays: data.statsDays.present ? data.statsDays.value : this.statsDays,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonalPreferencesRecord(')
          ..write('id: $id, ')
          ..write('singleton: $singleton, ')
          ..write('name: $name, ')
          ..write('goal: $goal, ')
          ..write('heightMm: $heightMm, ')
          ..write('weeklyWorkouts: $weeklyWorkouts, ')
          ..write('dailyKcal: $dailyKcal, ')
          ..write('sleepTargetMinutes: $sleepTargetMinutes, ')
          ..write('defaultFocus: $defaultFocus, ')
          ..write('statsDays: $statsDays, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    singleton,
    name,
    goal,
    heightMm,
    weeklyWorkouts,
    dailyKcal,
    sleepTargetMinutes,
    defaultFocus,
    statsDays,
    createdAtMs,
    updatedAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonalPreferencesRecord &&
          other.id == this.id &&
          other.singleton == this.singleton &&
          other.name == this.name &&
          other.goal == this.goal &&
          other.heightMm == this.heightMm &&
          other.weeklyWorkouts == this.weeklyWorkouts &&
          other.dailyKcal == this.dailyKcal &&
          other.sleepTargetMinutes == this.sleepTargetMinutes &&
          other.defaultFocus == this.defaultFocus &&
          other.statsDays == this.statsDays &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs);
}

class PersonalPreferencesCompanion
    extends UpdateCompanion<PersonalPreferencesRecord> {
  final Value<String> id;
  final Value<int> singleton;
  final Value<String> name;
  final Value<String> goal;
  final Value<int?> heightMm;
  final Value<int?> weeklyWorkouts;
  final Value<int?> dailyKcal;
  final Value<int?> sleepTargetMinutes;
  final Value<String> defaultFocus;
  final Value<int> statsDays;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const PersonalPreferencesCompanion({
    this.id = const Value.absent(),
    this.singleton = const Value.absent(),
    this.name = const Value.absent(),
    this.goal = const Value.absent(),
    this.heightMm = const Value.absent(),
    this.weeklyWorkouts = const Value.absent(),
    this.dailyKcal = const Value.absent(),
    this.sleepTargetMinutes = const Value.absent(),
    this.defaultFocus = const Value.absent(),
    this.statsDays = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PersonalPreferencesCompanion.insert({
    required String id,
    this.singleton = const Value.absent(),
    required String name,
    required String goal,
    this.heightMm = const Value.absent(),
    this.weeklyWorkouts = const Value.absent(),
    this.dailyKcal = const Value.absent(),
    this.sleepTargetMinutes = const Value.absent(),
    required String defaultFocus,
    required int statsDays,
    required int createdAtMs,
    required int updatedAtMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       goal = Value(goal),
       defaultFocus = Value(defaultFocus),
       statsDays = Value(statsDays),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<PersonalPreferencesRecord> custom({
    Expression<String>? id,
    Expression<int>? singleton,
    Expression<String>? name,
    Expression<String>? goal,
    Expression<int>? heightMm,
    Expression<int>? weeklyWorkouts,
    Expression<int>? dailyKcal,
    Expression<int>? sleepTargetMinutes,
    Expression<String>? defaultFocus,
    Expression<int>? statsDays,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (singleton != null) 'singleton': singleton,
      if (name != null) 'name': name,
      if (goal != null) 'goal': goal,
      if (heightMm != null) 'height_mm': heightMm,
      if (weeklyWorkouts != null) 'weekly_workouts': weeklyWorkouts,
      if (dailyKcal != null) 'daily_kcal': dailyKcal,
      if (sleepTargetMinutes != null)
        'sleep_target_minutes': sleepTargetMinutes,
      if (defaultFocus != null) 'default_focus': defaultFocus,
      if (statsDays != null) 'stats_days': statsDays,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PersonalPreferencesCompanion copyWith({
    Value<String>? id,
    Value<int>? singleton,
    Value<String>? name,
    Value<String>? goal,
    Value<int?>? heightMm,
    Value<int?>? weeklyWorkouts,
    Value<int?>? dailyKcal,
    Value<int?>? sleepTargetMinutes,
    Value<String>? defaultFocus,
    Value<int>? statsDays,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int>? rowid,
  }) {
    return PersonalPreferencesCompanion(
      id: id ?? this.id,
      singleton: singleton ?? this.singleton,
      name: name ?? this.name,
      goal: goal ?? this.goal,
      heightMm: heightMm ?? this.heightMm,
      weeklyWorkouts: weeklyWorkouts ?? this.weeklyWorkouts,
      dailyKcal: dailyKcal ?? this.dailyKcal,
      sleepTargetMinutes: sleepTargetMinutes ?? this.sleepTargetMinutes,
      defaultFocus: defaultFocus ?? this.defaultFocus,
      statsDays: statsDays ?? this.statsDays,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (singleton.present) {
      map['singleton'] = Variable<int>(singleton.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (goal.present) {
      map['goal'] = Variable<String>(goal.value);
    }
    if (heightMm.present) {
      map['height_mm'] = Variable<int>(heightMm.value);
    }
    if (weeklyWorkouts.present) {
      map['weekly_workouts'] = Variable<int>(weeklyWorkouts.value);
    }
    if (dailyKcal.present) {
      map['daily_kcal'] = Variable<int>(dailyKcal.value);
    }
    if (sleepTargetMinutes.present) {
      map['sleep_target_minutes'] = Variable<int>(sleepTargetMinutes.value);
    }
    if (defaultFocus.present) {
      map['default_focus'] = Variable<String>(defaultFocus.value);
    }
    if (statsDays.present) {
      map['stats_days'] = Variable<int>(statsDays.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonalPreferencesCompanion(')
          ..write('id: $id, ')
          ..write('singleton: $singleton, ')
          ..write('name: $name, ')
          ..write('goal: $goal, ')
          ..write('heightMm: $heightMm, ')
          ..write('weeklyWorkouts: $weeklyWorkouts, ')
          ..write('dailyKcal: $dailyKcal, ')
          ..write('sleepTargetMinutes: $sleepTargetMinutes, ')
          ..write('defaultFocus: $defaultFocus, ')
          ..write('statsDays: $statsDays, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BodyMeasurementsTable extends BodyMeasurements
    with TableInfo<$BodyMeasurementsTable, BodyMeasurementRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BodyMeasurementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _performedOnMeta = const VerificationMeta(
    'performedOn',
  );
  @override
  late final GeneratedColumn<String> performedOn = GeneratedColumn<String>(
    'performed_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minuteOfDayMeta = const VerificationMeta(
    'minuteOfDay',
  );
  @override
  late final GeneratedColumn<int> minuteOfDay = GeneratedColumn<int>(
    'minute_of_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weightGramsMeta = const VerificationMeta(
    'weightGrams',
  );
  @override
  late final GeneratedColumn<int> weightGrams = GeneratedColumn<int>(
    'weight_grams',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waistMmMeta = const VerificationMeta(
    'waistMm',
  );
  @override
  late final GeneratedColumn<int> waistMm = GeneratedColumn<int>(
    'waist_mm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    performedOn,
    minuteOfDay,
    weightGrams,
    waistMm,
    notes,
    createdAtMs,
    updatedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'body_measurements';
  @override
  VerificationContext validateIntegrity(
    Insertable<BodyMeasurementRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('performed_on')) {
      context.handle(
        _performedOnMeta,
        performedOn.isAcceptableOrUnknown(
          data['performed_on']!,
          _performedOnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_performedOnMeta);
    }
    if (data.containsKey('minute_of_day')) {
      context.handle(
        _minuteOfDayMeta,
        minuteOfDay.isAcceptableOrUnknown(
          data['minute_of_day']!,
          _minuteOfDayMeta,
        ),
      );
    }
    if (data.containsKey('weight_grams')) {
      context.handle(
        _weightGramsMeta,
        weightGrams.isAcceptableOrUnknown(
          data['weight_grams']!,
          _weightGramsMeta,
        ),
      );
    }
    if (data.containsKey('waist_mm')) {
      context.handle(
        _waistMmMeta,
        waistMm.isAcceptableOrUnknown(data['waist_mm']!, _waistMmMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    } else if (isInserting) {
      context.missing(_notesMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BodyMeasurementRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BodyMeasurementRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      performedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}performed_on'],
      )!,
      minuteOfDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute_of_day'],
      ),
      weightGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weight_grams'],
      ),
      waistMm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}waist_mm'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
    );
  }

  @override
  $BodyMeasurementsTable createAlias(String alias) {
    return $BodyMeasurementsTable(attachedDatabase, alias);
  }
}

class BodyMeasurementRecord extends DataClass
    implements Insertable<BodyMeasurementRecord> {
  final String id;
  final String performedOn;
  final int? minuteOfDay;
  final int? weightGrams;
  final int? waistMm;
  final String notes;
  final int createdAtMs;
  final int updatedAtMs;
  const BodyMeasurementRecord({
    required this.id,
    required this.performedOn,
    this.minuteOfDay,
    this.weightGrams,
    this.waistMm,
    required this.notes,
    required this.createdAtMs,
    required this.updatedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['performed_on'] = Variable<String>(performedOn);
    if (!nullToAbsent || minuteOfDay != null) {
      map['minute_of_day'] = Variable<int>(minuteOfDay);
    }
    if (!nullToAbsent || weightGrams != null) {
      map['weight_grams'] = Variable<int>(weightGrams);
    }
    if (!nullToAbsent || waistMm != null) {
      map['waist_mm'] = Variable<int>(waistMm);
    }
    map['notes'] = Variable<String>(notes);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  BodyMeasurementsCompanion toCompanion(bool nullToAbsent) {
    return BodyMeasurementsCompanion(
      id: Value(id),
      performedOn: Value(performedOn),
      minuteOfDay: minuteOfDay == null && nullToAbsent
          ? const Value.absent()
          : Value(minuteOfDay),
      weightGrams: weightGrams == null && nullToAbsent
          ? const Value.absent()
          : Value(weightGrams),
      waistMm: waistMm == null && nullToAbsent
          ? const Value.absent()
          : Value(waistMm),
      notes: Value(notes),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory BodyMeasurementRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BodyMeasurementRecord(
      id: serializer.fromJson<String>(json['id']),
      performedOn: serializer.fromJson<String>(json['performedOn']),
      minuteOfDay: serializer.fromJson<int?>(json['minuteOfDay']),
      weightGrams: serializer.fromJson<int?>(json['weightGrams']),
      waistMm: serializer.fromJson<int?>(json['waistMm']),
      notes: serializer.fromJson<String>(json['notes']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'performedOn': serializer.toJson<String>(performedOn),
      'minuteOfDay': serializer.toJson<int?>(minuteOfDay),
      'weightGrams': serializer.toJson<int?>(weightGrams),
      'waistMm': serializer.toJson<int?>(waistMm),
      'notes': serializer.toJson<String>(notes),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  BodyMeasurementRecord copyWith({
    String? id,
    String? performedOn,
    Value<int?> minuteOfDay = const Value.absent(),
    Value<int?> weightGrams = const Value.absent(),
    Value<int?> waistMm = const Value.absent(),
    String? notes,
    int? createdAtMs,
    int? updatedAtMs,
  }) => BodyMeasurementRecord(
    id: id ?? this.id,
    performedOn: performedOn ?? this.performedOn,
    minuteOfDay: minuteOfDay.present ? minuteOfDay.value : this.minuteOfDay,
    weightGrams: weightGrams.present ? weightGrams.value : this.weightGrams,
    waistMm: waistMm.present ? waistMm.value : this.waistMm,
    notes: notes ?? this.notes,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
  );
  BodyMeasurementRecord copyWithCompanion(BodyMeasurementsCompanion data) {
    return BodyMeasurementRecord(
      id: data.id.present ? data.id.value : this.id,
      performedOn: data.performedOn.present
          ? data.performedOn.value
          : this.performedOn,
      minuteOfDay: data.minuteOfDay.present
          ? data.minuteOfDay.value
          : this.minuteOfDay,
      weightGrams: data.weightGrams.present
          ? data.weightGrams.value
          : this.weightGrams,
      waistMm: data.waistMm.present ? data.waistMm.value : this.waistMm,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BodyMeasurementRecord(')
          ..write('id: $id, ')
          ..write('performedOn: $performedOn, ')
          ..write('minuteOfDay: $minuteOfDay, ')
          ..write('weightGrams: $weightGrams, ')
          ..write('waistMm: $waistMm, ')
          ..write('notes: $notes, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    performedOn,
    minuteOfDay,
    weightGrams,
    waistMm,
    notes,
    createdAtMs,
    updatedAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BodyMeasurementRecord &&
          other.id == this.id &&
          other.performedOn == this.performedOn &&
          other.minuteOfDay == this.minuteOfDay &&
          other.weightGrams == this.weightGrams &&
          other.waistMm == this.waistMm &&
          other.notes == this.notes &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs);
}

class BodyMeasurementsCompanion extends UpdateCompanion<BodyMeasurementRecord> {
  final Value<String> id;
  final Value<String> performedOn;
  final Value<int?> minuteOfDay;
  final Value<int?> weightGrams;
  final Value<int?> waistMm;
  final Value<String> notes;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const BodyMeasurementsCompanion({
    this.id = const Value.absent(),
    this.performedOn = const Value.absent(),
    this.minuteOfDay = const Value.absent(),
    this.weightGrams = const Value.absent(),
    this.waistMm = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BodyMeasurementsCompanion.insert({
    required String id,
    required String performedOn,
    this.minuteOfDay = const Value.absent(),
    this.weightGrams = const Value.absent(),
    this.waistMm = const Value.absent(),
    required String notes,
    required int createdAtMs,
    required int updatedAtMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       performedOn = Value(performedOn),
       notes = Value(notes),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<BodyMeasurementRecord> custom({
    Expression<String>? id,
    Expression<String>? performedOn,
    Expression<int>? minuteOfDay,
    Expression<int>? weightGrams,
    Expression<int>? waistMm,
    Expression<String>? notes,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (performedOn != null) 'performed_on': performedOn,
      if (minuteOfDay != null) 'minute_of_day': minuteOfDay,
      if (weightGrams != null) 'weight_grams': weightGrams,
      if (waistMm != null) 'waist_mm': waistMm,
      if (notes != null) 'notes': notes,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BodyMeasurementsCompanion copyWith({
    Value<String>? id,
    Value<String>? performedOn,
    Value<int?>? minuteOfDay,
    Value<int?>? weightGrams,
    Value<int?>? waistMm,
    Value<String>? notes,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int>? rowid,
  }) {
    return BodyMeasurementsCompanion(
      id: id ?? this.id,
      performedOn: performedOn ?? this.performedOn,
      minuteOfDay: minuteOfDay ?? this.minuteOfDay,
      weightGrams: weightGrams ?? this.weightGrams,
      waistMm: waistMm ?? this.waistMm,
      notes: notes ?? this.notes,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (performedOn.present) {
      map['performed_on'] = Variable<String>(performedOn.value);
    }
    if (minuteOfDay.present) {
      map['minute_of_day'] = Variable<int>(minuteOfDay.value);
    }
    if (weightGrams.present) {
      map['weight_grams'] = Variable<int>(weightGrams.value);
    }
    if (waistMm.present) {
      map['waist_mm'] = Variable<int>(waistMm.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BodyMeasurementsCompanion(')
          ..write('id: $id, ')
          ..write('performedOn: $performedOn, ')
          ..write('minuteOfDay: $minuteOfDay, ')
          ..write('weightGrams: $weightGrams, ')
          ..write('waistMm: $waistMm, ')
          ..write('notes: $notes, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SleepEntriesTable extends SleepEntries
    with TableInfo<$SleepEntriesTable, SleepEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SleepEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startAtMsMeta = const VerificationMeta(
    'startAtMs',
  );
  @override
  late final GeneratedColumn<int> startAtMs = GeneratedColumn<int>(
    'start_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endAtMsMeta = const VerificationMeta(
    'endAtMs',
  );
  @override
  late final GeneratedColumn<int> endAtMs = GeneratedColumn<int>(
    'end_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startOffsetMinutesMeta =
      const VerificationMeta('startOffsetMinutes');
  @override
  late final GeneratedColumn<int> startOffsetMinutes = GeneratedColumn<int>(
    'start_offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endOffsetMinutesMeta = const VerificationMeta(
    'endOffsetMinutes',
  );
  @override
  late final GeneratedColumn<int> endOffsetMinutes = GeneratedColumn<int>(
    'end_offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qualityMeta = const VerificationMeta(
    'quality',
  );
  @override
  late final GeneratedColumn<int> quality = GeneratedColumn<int>(
    'quality',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startAtMs,
    endAtMs,
    startOffsetMinutes,
    endOffsetMinutes,
    quality,
    notes,
    createdAtMs,
    updatedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sleep_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SleepEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('start_at_ms')) {
      context.handle(
        _startAtMsMeta,
        startAtMs.isAcceptableOrUnknown(data['start_at_ms']!, _startAtMsMeta),
      );
    } else if (isInserting) {
      context.missing(_startAtMsMeta);
    }
    if (data.containsKey('end_at_ms')) {
      context.handle(
        _endAtMsMeta,
        endAtMs.isAcceptableOrUnknown(data['end_at_ms']!, _endAtMsMeta),
      );
    } else if (isInserting) {
      context.missing(_endAtMsMeta);
    }
    if (data.containsKey('start_offset_minutes')) {
      context.handle(
        _startOffsetMinutesMeta,
        startOffsetMinutes.isAcceptableOrUnknown(
          data['start_offset_minutes']!,
          _startOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startOffsetMinutesMeta);
    }
    if (data.containsKey('end_offset_minutes')) {
      context.handle(
        _endOffsetMinutesMeta,
        endOffsetMinutes.isAcceptableOrUnknown(
          data['end_offset_minutes']!,
          _endOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_endOffsetMinutesMeta);
    }
    if (data.containsKey('quality')) {
      context.handle(
        _qualityMeta,
        quality.isAcceptableOrUnknown(data['quality']!, _qualityMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    } else if (isInserting) {
      context.missing(_notesMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SleepEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SleepEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      startAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_at_ms'],
      )!,
      endAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_at_ms'],
      )!,
      startOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_offset_minutes'],
      )!,
      endOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_offset_minutes'],
      )!,
      quality: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quality'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
    );
  }

  @override
  $SleepEntriesTable createAlias(String alias) {
    return $SleepEntriesTable(attachedDatabase, alias);
  }
}

class SleepEntry extends DataClass implements Insertable<SleepEntry> {
  final String id;
  final int startAtMs;
  final int endAtMs;
  final int startOffsetMinutes;
  final int endOffsetMinutes;
  final int? quality;
  final String notes;
  final int createdAtMs;
  final int updatedAtMs;
  const SleepEntry({
    required this.id,
    required this.startAtMs,
    required this.endAtMs,
    required this.startOffsetMinutes,
    required this.endOffsetMinutes,
    this.quality,
    required this.notes,
    required this.createdAtMs,
    required this.updatedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['start_at_ms'] = Variable<int>(startAtMs);
    map['end_at_ms'] = Variable<int>(endAtMs);
    map['start_offset_minutes'] = Variable<int>(startOffsetMinutes);
    map['end_offset_minutes'] = Variable<int>(endOffsetMinutes);
    if (!nullToAbsent || quality != null) {
      map['quality'] = Variable<int>(quality);
    }
    map['notes'] = Variable<String>(notes);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  SleepEntriesCompanion toCompanion(bool nullToAbsent) {
    return SleepEntriesCompanion(
      id: Value(id),
      startAtMs: Value(startAtMs),
      endAtMs: Value(endAtMs),
      startOffsetMinutes: Value(startOffsetMinutes),
      endOffsetMinutes: Value(endOffsetMinutes),
      quality: quality == null && nullToAbsent
          ? const Value.absent()
          : Value(quality),
      notes: Value(notes),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory SleepEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SleepEntry(
      id: serializer.fromJson<String>(json['id']),
      startAtMs: serializer.fromJson<int>(json['startAtMs']),
      endAtMs: serializer.fromJson<int>(json['endAtMs']),
      startOffsetMinutes: serializer.fromJson<int>(json['startOffsetMinutes']),
      endOffsetMinutes: serializer.fromJson<int>(json['endOffsetMinutes']),
      quality: serializer.fromJson<int?>(json['quality']),
      notes: serializer.fromJson<String>(json['notes']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'startAtMs': serializer.toJson<int>(startAtMs),
      'endAtMs': serializer.toJson<int>(endAtMs),
      'startOffsetMinutes': serializer.toJson<int>(startOffsetMinutes),
      'endOffsetMinutes': serializer.toJson<int>(endOffsetMinutes),
      'quality': serializer.toJson<int?>(quality),
      'notes': serializer.toJson<String>(notes),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  SleepEntry copyWith({
    String? id,
    int? startAtMs,
    int? endAtMs,
    int? startOffsetMinutes,
    int? endOffsetMinutes,
    Value<int?> quality = const Value.absent(),
    String? notes,
    int? createdAtMs,
    int? updatedAtMs,
  }) => SleepEntry(
    id: id ?? this.id,
    startAtMs: startAtMs ?? this.startAtMs,
    endAtMs: endAtMs ?? this.endAtMs,
    startOffsetMinutes: startOffsetMinutes ?? this.startOffsetMinutes,
    endOffsetMinutes: endOffsetMinutes ?? this.endOffsetMinutes,
    quality: quality.present ? quality.value : this.quality,
    notes: notes ?? this.notes,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
  );
  SleepEntry copyWithCompanion(SleepEntriesCompanion data) {
    return SleepEntry(
      id: data.id.present ? data.id.value : this.id,
      startAtMs: data.startAtMs.present ? data.startAtMs.value : this.startAtMs,
      endAtMs: data.endAtMs.present ? data.endAtMs.value : this.endAtMs,
      startOffsetMinutes: data.startOffsetMinutes.present
          ? data.startOffsetMinutes.value
          : this.startOffsetMinutes,
      endOffsetMinutes: data.endOffsetMinutes.present
          ? data.endOffsetMinutes.value
          : this.endOffsetMinutes,
      quality: data.quality.present ? data.quality.value : this.quality,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SleepEntry(')
          ..write('id: $id, ')
          ..write('startAtMs: $startAtMs, ')
          ..write('endAtMs: $endAtMs, ')
          ..write('startOffsetMinutes: $startOffsetMinutes, ')
          ..write('endOffsetMinutes: $endOffsetMinutes, ')
          ..write('quality: $quality, ')
          ..write('notes: $notes, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startAtMs,
    endAtMs,
    startOffsetMinutes,
    endOffsetMinutes,
    quality,
    notes,
    createdAtMs,
    updatedAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SleepEntry &&
          other.id == this.id &&
          other.startAtMs == this.startAtMs &&
          other.endAtMs == this.endAtMs &&
          other.startOffsetMinutes == this.startOffsetMinutes &&
          other.endOffsetMinutes == this.endOffsetMinutes &&
          other.quality == this.quality &&
          other.notes == this.notes &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs);
}

class SleepEntriesCompanion extends UpdateCompanion<SleepEntry> {
  final Value<String> id;
  final Value<int> startAtMs;
  final Value<int> endAtMs;
  final Value<int> startOffsetMinutes;
  final Value<int> endOffsetMinutes;
  final Value<int?> quality;
  final Value<String> notes;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const SleepEntriesCompanion({
    this.id = const Value.absent(),
    this.startAtMs = const Value.absent(),
    this.endAtMs = const Value.absent(),
    this.startOffsetMinutes = const Value.absent(),
    this.endOffsetMinutes = const Value.absent(),
    this.quality = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SleepEntriesCompanion.insert({
    required String id,
    required int startAtMs,
    required int endAtMs,
    required int startOffsetMinutes,
    required int endOffsetMinutes,
    this.quality = const Value.absent(),
    required String notes,
    required int createdAtMs,
    required int updatedAtMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       startAtMs = Value(startAtMs),
       endAtMs = Value(endAtMs),
       startOffsetMinutes = Value(startOffsetMinutes),
       endOffsetMinutes = Value(endOffsetMinutes),
       notes = Value(notes),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<SleepEntry> custom({
    Expression<String>? id,
    Expression<int>? startAtMs,
    Expression<int>? endAtMs,
    Expression<int>? startOffsetMinutes,
    Expression<int>? endOffsetMinutes,
    Expression<int>? quality,
    Expression<String>? notes,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startAtMs != null) 'start_at_ms': startAtMs,
      if (endAtMs != null) 'end_at_ms': endAtMs,
      if (startOffsetMinutes != null)
        'start_offset_minutes': startOffsetMinutes,
      if (endOffsetMinutes != null) 'end_offset_minutes': endOffsetMinutes,
      if (quality != null) 'quality': quality,
      if (notes != null) 'notes': notes,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SleepEntriesCompanion copyWith({
    Value<String>? id,
    Value<int>? startAtMs,
    Value<int>? endAtMs,
    Value<int>? startOffsetMinutes,
    Value<int>? endOffsetMinutes,
    Value<int?>? quality,
    Value<String>? notes,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int>? rowid,
  }) {
    return SleepEntriesCompanion(
      id: id ?? this.id,
      startAtMs: startAtMs ?? this.startAtMs,
      endAtMs: endAtMs ?? this.endAtMs,
      startOffsetMinutes: startOffsetMinutes ?? this.startOffsetMinutes,
      endOffsetMinutes: endOffsetMinutes ?? this.endOffsetMinutes,
      quality: quality ?? this.quality,
      notes: notes ?? this.notes,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (startAtMs.present) {
      map['start_at_ms'] = Variable<int>(startAtMs.value);
    }
    if (endAtMs.present) {
      map['end_at_ms'] = Variable<int>(endAtMs.value);
    }
    if (startOffsetMinutes.present) {
      map['start_offset_minutes'] = Variable<int>(startOffsetMinutes.value);
    }
    if (endOffsetMinutes.present) {
      map['end_offset_minutes'] = Variable<int>(endOffsetMinutes.value);
    }
    if (quality.present) {
      map['quality'] = Variable<int>(quality.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SleepEntriesCompanion(')
          ..write('id: $id, ')
          ..write('startAtMs: $startAtMs, ')
          ..write('endAtMs: $endAtMs, ')
          ..write('startOffsetMinutes: $startOffsetMinutes, ')
          ..write('endOffsetMinutes: $endOffsetMinutes, ')
          ..write('quality: $quality, ')
          ..write('notes: $notes, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutRoutinesTable extends WorkoutRoutines
    with TableInfo<$WorkoutRoutinesTable, WorkoutRoutine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutRoutinesTable(this.attachedDatabase, [this._alias]);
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, createdAtMs, updatedAtMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_routines';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutRoutine> instance, {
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
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutRoutine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutRoutine(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
    );
  }

  @override
  $WorkoutRoutinesTable createAlias(String alias) {
    return $WorkoutRoutinesTable(attachedDatabase, alias);
  }
}

class WorkoutRoutine extends DataClass implements Insertable<WorkoutRoutine> {
  final String id;
  final String name;
  final int createdAtMs;
  final int updatedAtMs;
  const WorkoutRoutine({
    required this.id,
    required this.name,
    required this.createdAtMs,
    required this.updatedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  WorkoutRoutinesCompanion toCompanion(bool nullToAbsent) {
    return WorkoutRoutinesCompanion(
      id: Value(id),
      name: Value(name),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory WorkoutRoutine.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutRoutine(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  WorkoutRoutine copyWith({
    String? id,
    String? name,
    int? createdAtMs,
    int? updatedAtMs,
  }) => WorkoutRoutine(
    id: id ?? this.id,
    name: name ?? this.name,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
  );
  WorkoutRoutine copyWithCompanion(WorkoutRoutinesCompanion data) {
    return WorkoutRoutine(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutRoutine(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, createdAtMs, updatedAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutRoutine &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs);
}

class WorkoutRoutinesCompanion extends UpdateCompanion<WorkoutRoutine> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const WorkoutRoutinesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutRoutinesCompanion.insert({
    required String id,
    required String name,
    required int createdAtMs,
    required int updatedAtMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<WorkoutRoutine> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutRoutinesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<int>? rowid,
  }) {
    return WorkoutRoutinesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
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
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutRoutinesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoutineExercisesTable extends RoutineExercises
    with TableInfo<$RoutineExercisesTable, RoutineExercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutineExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_routines (id)',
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
  static const VerificationMeta _muscleGroupMeta = const VerificationMeta(
    'muscleGroup',
  );
  @override
  late final GeneratedColumn<String> muscleGroup = GeneratedColumn<String>(
    'muscle_group',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetSetsMeta = const VerificationMeta(
    'targetSets',
  );
  @override
  late final GeneratedColumn<int> targetSets = GeneratedColumn<int>(
    'target_sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetRepsMeta = const VerificationMeta(
    'targetReps',
  );
  @override
  late final GeneratedColumn<int> targetReps = GeneratedColumn<int>(
    'target_reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _defaultMilliLbMeta = const VerificationMeta(
    'defaultMilliLb',
  );
  @override
  late final GeneratedColumn<int> defaultMilliLb = GeneratedColumn<int>(
    'default_milli_lb',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    routineId,
    name,
    muscleGroup,
    position,
    targetSets,
    targetReps,
    defaultMilliLb,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routine_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineExercise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('muscle_group')) {
      context.handle(
        _muscleGroupMeta,
        muscleGroup.isAcceptableOrUnknown(
          data['muscle_group']!,
          _muscleGroupMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_muscleGroupMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('target_sets')) {
      context.handle(
        _targetSetsMeta,
        targetSets.isAcceptableOrUnknown(data['target_sets']!, _targetSetsMeta),
      );
    } else if (isInserting) {
      context.missing(_targetSetsMeta);
    }
    if (data.containsKey('target_reps')) {
      context.handle(
        _targetRepsMeta,
        targetReps.isAcceptableOrUnknown(data['target_reps']!, _targetRepsMeta),
      );
    } else if (isInserting) {
      context.missing(_targetRepsMeta);
    }
    if (data.containsKey('default_milli_lb')) {
      context.handle(
        _defaultMilliLbMeta,
        defaultMilliLb.isAcceptableOrUnknown(
          data['default_milli_lb']!,
          _defaultMilliLbMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_defaultMilliLbMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutineExercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineExercise(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      muscleGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}muscle_group'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      targetSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_sets'],
      )!,
      targetReps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_reps'],
      )!,
      defaultMilliLb: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_milli_lb'],
      )!,
    );
  }

  @override
  $RoutineExercisesTable createAlias(String alias) {
    return $RoutineExercisesTable(attachedDatabase, alias);
  }
}

class RoutineExercise extends DataClass implements Insertable<RoutineExercise> {
  final String id;
  final String routineId;
  final String name;
  final String muscleGroup;
  final int position;
  final int targetSets;
  final int targetReps;
  final int defaultMilliLb;
  const RoutineExercise({
    required this.id,
    required this.routineId,
    required this.name,
    required this.muscleGroup,
    required this.position,
    required this.targetSets,
    required this.targetReps,
    required this.defaultMilliLb,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['routine_id'] = Variable<String>(routineId);
    map['name'] = Variable<String>(name);
    map['muscle_group'] = Variable<String>(muscleGroup);
    map['position'] = Variable<int>(position);
    map['target_sets'] = Variable<int>(targetSets);
    map['target_reps'] = Variable<int>(targetReps);
    map['default_milli_lb'] = Variable<int>(defaultMilliLb);
    return map;
  }

  RoutineExercisesCompanion toCompanion(bool nullToAbsent) {
    return RoutineExercisesCompanion(
      id: Value(id),
      routineId: Value(routineId),
      name: Value(name),
      muscleGroup: Value(muscleGroup),
      position: Value(position),
      targetSets: Value(targetSets),
      targetReps: Value(targetReps),
      defaultMilliLb: Value(defaultMilliLb),
    );
  }

  factory RoutineExercise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineExercise(
      id: serializer.fromJson<String>(json['id']),
      routineId: serializer.fromJson<String>(json['routineId']),
      name: serializer.fromJson<String>(json['name']),
      muscleGroup: serializer.fromJson<String>(json['muscleGroup']),
      position: serializer.fromJson<int>(json['position']),
      targetSets: serializer.fromJson<int>(json['targetSets']),
      targetReps: serializer.fromJson<int>(json['targetReps']),
      defaultMilliLb: serializer.fromJson<int>(json['defaultMilliLb']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'routineId': serializer.toJson<String>(routineId),
      'name': serializer.toJson<String>(name),
      'muscleGroup': serializer.toJson<String>(muscleGroup),
      'position': serializer.toJson<int>(position),
      'targetSets': serializer.toJson<int>(targetSets),
      'targetReps': serializer.toJson<int>(targetReps),
      'defaultMilliLb': serializer.toJson<int>(defaultMilliLb),
    };
  }

  RoutineExercise copyWith({
    String? id,
    String? routineId,
    String? name,
    String? muscleGroup,
    int? position,
    int? targetSets,
    int? targetReps,
    int? defaultMilliLb,
  }) => RoutineExercise(
    id: id ?? this.id,
    routineId: routineId ?? this.routineId,
    name: name ?? this.name,
    muscleGroup: muscleGroup ?? this.muscleGroup,
    position: position ?? this.position,
    targetSets: targetSets ?? this.targetSets,
    targetReps: targetReps ?? this.targetReps,
    defaultMilliLb: defaultMilliLb ?? this.defaultMilliLb,
  );
  RoutineExercise copyWithCompanion(RoutineExercisesCompanion data) {
    return RoutineExercise(
      id: data.id.present ? data.id.value : this.id,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      name: data.name.present ? data.name.value : this.name,
      muscleGroup: data.muscleGroup.present
          ? data.muscleGroup.value
          : this.muscleGroup,
      position: data.position.present ? data.position.value : this.position,
      targetSets: data.targetSets.present
          ? data.targetSets.value
          : this.targetSets,
      targetReps: data.targetReps.present
          ? data.targetReps.value
          : this.targetReps,
      defaultMilliLb: data.defaultMilliLb.present
          ? data.defaultMilliLb.value
          : this.defaultMilliLb,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineExercise(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('name: $name, ')
          ..write('muscleGroup: $muscleGroup, ')
          ..write('position: $position, ')
          ..write('targetSets: $targetSets, ')
          ..write('targetReps: $targetReps, ')
          ..write('defaultMilliLb: $defaultMilliLb')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    routineId,
    name,
    muscleGroup,
    position,
    targetSets,
    targetReps,
    defaultMilliLb,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineExercise &&
          other.id == this.id &&
          other.routineId == this.routineId &&
          other.name == this.name &&
          other.muscleGroup == this.muscleGroup &&
          other.position == this.position &&
          other.targetSets == this.targetSets &&
          other.targetReps == this.targetReps &&
          other.defaultMilliLb == this.defaultMilliLb);
}

class RoutineExercisesCompanion extends UpdateCompanion<RoutineExercise> {
  final Value<String> id;
  final Value<String> routineId;
  final Value<String> name;
  final Value<String> muscleGroup;
  final Value<int> position;
  final Value<int> targetSets;
  final Value<int> targetReps;
  final Value<int> defaultMilliLb;
  final Value<int> rowid;
  const RoutineExercisesCompanion({
    this.id = const Value.absent(),
    this.routineId = const Value.absent(),
    this.name = const Value.absent(),
    this.muscleGroup = const Value.absent(),
    this.position = const Value.absent(),
    this.targetSets = const Value.absent(),
    this.targetReps = const Value.absent(),
    this.defaultMilliLb = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutineExercisesCompanion.insert({
    required String id,
    required String routineId,
    required String name,
    required String muscleGroup,
    required int position,
    required int targetSets,
    required int targetReps,
    required int defaultMilliLb,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       routineId = Value(routineId),
       name = Value(name),
       muscleGroup = Value(muscleGroup),
       position = Value(position),
       targetSets = Value(targetSets),
       targetReps = Value(targetReps),
       defaultMilliLb = Value(defaultMilliLb);
  static Insertable<RoutineExercise> custom({
    Expression<String>? id,
    Expression<String>? routineId,
    Expression<String>? name,
    Expression<String>? muscleGroup,
    Expression<int>? position,
    Expression<int>? targetSets,
    Expression<int>? targetReps,
    Expression<int>? defaultMilliLb,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routineId != null) 'routine_id': routineId,
      if (name != null) 'name': name,
      if (muscleGroup != null) 'muscle_group': muscleGroup,
      if (position != null) 'position': position,
      if (targetSets != null) 'target_sets': targetSets,
      if (targetReps != null) 'target_reps': targetReps,
      if (defaultMilliLb != null) 'default_milli_lb': defaultMilliLb,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutineExercisesCompanion copyWith({
    Value<String>? id,
    Value<String>? routineId,
    Value<String>? name,
    Value<String>? muscleGroup,
    Value<int>? position,
    Value<int>? targetSets,
    Value<int>? targetReps,
    Value<int>? defaultMilliLb,
    Value<int>? rowid,
  }) {
    return RoutineExercisesCompanion(
      id: id ?? this.id,
      routineId: routineId ?? this.routineId,
      name: name ?? this.name,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      position: position ?? this.position,
      targetSets: targetSets ?? this.targetSets,
      targetReps: targetReps ?? this.targetReps,
      defaultMilliLb: defaultMilliLb ?? this.defaultMilliLb,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (muscleGroup.present) {
      map['muscle_group'] = Variable<String>(muscleGroup.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (targetSets.present) {
      map['target_sets'] = Variable<int>(targetSets.value);
    }
    if (targetReps.present) {
      map['target_reps'] = Variable<int>(targetReps.value);
    }
    if (defaultMilliLb.present) {
      map['default_milli_lb'] = Variable<int>(defaultMilliLb.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutineExercisesCompanion(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('name: $name, ')
          ..write('muscleGroup: $muscleGroup, ')
          ..write('position: $position, ')
          ..write('targetSets: $targetSets, ')
          ..write('targetReps: $targetReps, ')
          ..write('defaultMilliLb: $defaultMilliLb, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FoodsTable extends Foods with TableInfo<$FoodsTable, Food> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodsTable(this.attachedDatabase, [this._alias]);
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _servingMeta = const VerificationMeta(
    'serving',
  );
  @override
  late final GeneratedColumn<String> serving = GeneratedColumn<String>(
    'serving',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kcalMeta = const VerificationMeta('kcal');
  @override
  late final GeneratedColumn<int> kcal = GeneratedColumn<int>(
    'kcal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proteinMilliGMeta = const VerificationMeta(
    'proteinMilliG',
  );
  @override
  late final GeneratedColumn<int> proteinMilliG = GeneratedColumn<int>(
    'protein_milli_g',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carbsMilliGMeta = const VerificationMeta(
    'carbsMilliG',
  );
  @override
  late final GeneratedColumn<int> carbsMilliG = GeneratedColumn<int>(
    'carbs_milli_g',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fatMilliGMeta = const VerificationMeta(
    'fatMilliG',
  );
  @override
  late final GeneratedColumn<int> fatMilliG = GeneratedColumn<int>(
    'fat_milli_g',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    serving,
    kcal,
    proteinMilliG,
    carbsMilliG,
    fatMilliG,
    updatedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'foods';
  @override
  VerificationContext validateIntegrity(
    Insertable<Food> instance, {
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
    if (data.containsKey('serving')) {
      context.handle(
        _servingMeta,
        serving.isAcceptableOrUnknown(data['serving']!, _servingMeta),
      );
    } else if (isInserting) {
      context.missing(_servingMeta);
    }
    if (data.containsKey('kcal')) {
      context.handle(
        _kcalMeta,
        kcal.isAcceptableOrUnknown(data['kcal']!, _kcalMeta),
      );
    } else if (isInserting) {
      context.missing(_kcalMeta);
    }
    if (data.containsKey('protein_milli_g')) {
      context.handle(
        _proteinMilliGMeta,
        proteinMilliG.isAcceptableOrUnknown(
          data['protein_milli_g']!,
          _proteinMilliGMeta,
        ),
      );
    }
    if (data.containsKey('carbs_milli_g')) {
      context.handle(
        _carbsMilliGMeta,
        carbsMilliG.isAcceptableOrUnknown(
          data['carbs_milli_g']!,
          _carbsMilliGMeta,
        ),
      );
    }
    if (data.containsKey('fat_milli_g')) {
      context.handle(
        _fatMilliGMeta,
        fatMilliG.isAcceptableOrUnknown(data['fat_milli_g']!, _fatMilliGMeta),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Food map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Food(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      serving: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}serving'],
      )!,
      kcal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kcal'],
      )!,
      proteinMilliG: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}protein_milli_g'],
      ),
      carbsMilliG: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}carbs_milli_g'],
      ),
      fatMilliG: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fat_milli_g'],
      ),
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
    );
  }

  @override
  $FoodsTable createAlias(String alias) {
    return $FoodsTable(attachedDatabase, alias);
  }
}

class Food extends DataClass implements Insertable<Food> {
  final String id;
  final String name;
  final String serving;
  final int kcal;
  final int? proteinMilliG;
  final int? carbsMilliG;
  final int? fatMilliG;
  final int updatedAtMs;
  const Food({
    required this.id,
    required this.name,
    required this.serving,
    required this.kcal,
    this.proteinMilliG,
    this.carbsMilliG,
    this.fatMilliG,
    required this.updatedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['serving'] = Variable<String>(serving);
    map['kcal'] = Variable<int>(kcal);
    if (!nullToAbsent || proteinMilliG != null) {
      map['protein_milli_g'] = Variable<int>(proteinMilliG);
    }
    if (!nullToAbsent || carbsMilliG != null) {
      map['carbs_milli_g'] = Variable<int>(carbsMilliG);
    }
    if (!nullToAbsent || fatMilliG != null) {
      map['fat_milli_g'] = Variable<int>(fatMilliG);
    }
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  FoodsCompanion toCompanion(bool nullToAbsent) {
    return FoodsCompanion(
      id: Value(id),
      name: Value(name),
      serving: Value(serving),
      kcal: Value(kcal),
      proteinMilliG: proteinMilliG == null && nullToAbsent
          ? const Value.absent()
          : Value(proteinMilliG),
      carbsMilliG: carbsMilliG == null && nullToAbsent
          ? const Value.absent()
          : Value(carbsMilliG),
      fatMilliG: fatMilliG == null && nullToAbsent
          ? const Value.absent()
          : Value(fatMilliG),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory Food.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Food(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      serving: serializer.fromJson<String>(json['serving']),
      kcal: serializer.fromJson<int>(json['kcal']),
      proteinMilliG: serializer.fromJson<int?>(json['proteinMilliG']),
      carbsMilliG: serializer.fromJson<int?>(json['carbsMilliG']),
      fatMilliG: serializer.fromJson<int?>(json['fatMilliG']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'serving': serializer.toJson<String>(serving),
      'kcal': serializer.toJson<int>(kcal),
      'proteinMilliG': serializer.toJson<int?>(proteinMilliG),
      'carbsMilliG': serializer.toJson<int?>(carbsMilliG),
      'fatMilliG': serializer.toJson<int?>(fatMilliG),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  Food copyWith({
    String? id,
    String? name,
    String? serving,
    int? kcal,
    Value<int?> proteinMilliG = const Value.absent(),
    Value<int?> carbsMilliG = const Value.absent(),
    Value<int?> fatMilliG = const Value.absent(),
    int? updatedAtMs,
  }) => Food(
    id: id ?? this.id,
    name: name ?? this.name,
    serving: serving ?? this.serving,
    kcal: kcal ?? this.kcal,
    proteinMilliG: proteinMilliG.present
        ? proteinMilliG.value
        : this.proteinMilliG,
    carbsMilliG: carbsMilliG.present ? carbsMilliG.value : this.carbsMilliG,
    fatMilliG: fatMilliG.present ? fatMilliG.value : this.fatMilliG,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
  );
  Food copyWithCompanion(FoodsCompanion data) {
    return Food(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      serving: data.serving.present ? data.serving.value : this.serving,
      kcal: data.kcal.present ? data.kcal.value : this.kcal,
      proteinMilliG: data.proteinMilliG.present
          ? data.proteinMilliG.value
          : this.proteinMilliG,
      carbsMilliG: data.carbsMilliG.present
          ? data.carbsMilliG.value
          : this.carbsMilliG,
      fatMilliG: data.fatMilliG.present ? data.fatMilliG.value : this.fatMilliG,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Food(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('serving: $serving, ')
          ..write('kcal: $kcal, ')
          ..write('proteinMilliG: $proteinMilliG, ')
          ..write('carbsMilliG: $carbsMilliG, ')
          ..write('fatMilliG: $fatMilliG, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    serving,
    kcal,
    proteinMilliG,
    carbsMilliG,
    fatMilliG,
    updatedAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Food &&
          other.id == this.id &&
          other.name == this.name &&
          other.serving == this.serving &&
          other.kcal == this.kcal &&
          other.proteinMilliG == this.proteinMilliG &&
          other.carbsMilliG == this.carbsMilliG &&
          other.fatMilliG == this.fatMilliG &&
          other.updatedAtMs == this.updatedAtMs);
}

class FoodsCompanion extends UpdateCompanion<Food> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> serving;
  final Value<int> kcal;
  final Value<int?> proteinMilliG;
  final Value<int?> carbsMilliG;
  final Value<int?> fatMilliG;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const FoodsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.serving = const Value.absent(),
    this.kcal = const Value.absent(),
    this.proteinMilliG = const Value.absent(),
    this.carbsMilliG = const Value.absent(),
    this.fatMilliG = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FoodsCompanion.insert({
    required String id,
    required String name,
    required String serving,
    required int kcal,
    this.proteinMilliG = const Value.absent(),
    this.carbsMilliG = const Value.absent(),
    this.fatMilliG = const Value.absent(),
    required int updatedAtMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       serving = Value(serving),
       kcal = Value(kcal),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<Food> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? serving,
    Expression<int>? kcal,
    Expression<int>? proteinMilliG,
    Expression<int>? carbsMilliG,
    Expression<int>? fatMilliG,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (serving != null) 'serving': serving,
      if (kcal != null) 'kcal': kcal,
      if (proteinMilliG != null) 'protein_milli_g': proteinMilliG,
      if (carbsMilliG != null) 'carbs_milli_g': carbsMilliG,
      if (fatMilliG != null) 'fat_milli_g': fatMilliG,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FoodsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? serving,
    Value<int>? kcal,
    Value<int?>? proteinMilliG,
    Value<int?>? carbsMilliG,
    Value<int?>? fatMilliG,
    Value<int>? updatedAtMs,
    Value<int>? rowid,
  }) {
    return FoodsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      serving: serving ?? this.serving,
      kcal: kcal ?? this.kcal,
      proteinMilliG: proteinMilliG ?? this.proteinMilliG,
      carbsMilliG: carbsMilliG ?? this.carbsMilliG,
      fatMilliG: fatMilliG ?? this.fatMilliG,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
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
    if (serving.present) {
      map['serving'] = Variable<String>(serving.value);
    }
    if (kcal.present) {
      map['kcal'] = Variable<int>(kcal.value);
    }
    if (proteinMilliG.present) {
      map['protein_milli_g'] = Variable<int>(proteinMilliG.value);
    }
    if (carbsMilliG.present) {
      map['carbs_milli_g'] = Variable<int>(carbsMilliG.value);
    }
    if (fatMilliG.present) {
      map['fat_milli_g'] = Variable<int>(fatMilliG.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('serving: $serving, ')
          ..write('kcal: $kcal, ')
          ..write('proteinMilliG: $proteinMilliG, ')
          ..write('carbsMilliG: $carbsMilliG, ')
          ..write('fatMilliG: $fatMilliG, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WaterEntriesTable extends WaterEntries
    with TableInfo<$WaterEntriesTable, WaterEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WaterEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _performedOnMeta = const VerificationMeta(
    'performedOn',
  );
  @override
  late final GeneratedColumn<String> performedOn = GeneratedColumn<String>(
    'performed_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minuteOfDayMeta = const VerificationMeta(
    'minuteOfDay',
  );
  @override
  late final GeneratedColumn<int> minuteOfDay = GeneratedColumn<int>(
    'minute_of_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMlMeta = const VerificationMeta(
    'amountMl',
  );
  @override
  late final GeneratedColumn<int> amountMl = GeneratedColumn<int>(
    'amount_ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    performedOn,
    minuteOfDay,
    amountMl,
    createdAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'water_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<WaterEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('performed_on')) {
      context.handle(
        _performedOnMeta,
        performedOn.isAcceptableOrUnknown(
          data['performed_on']!,
          _performedOnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_performedOnMeta);
    }
    if (data.containsKey('minute_of_day')) {
      context.handle(
        _minuteOfDayMeta,
        minuteOfDay.isAcceptableOrUnknown(
          data['minute_of_day']!,
          _minuteOfDayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_minuteOfDayMeta);
    }
    if (data.containsKey('amount_ml')) {
      context.handle(
        _amountMlMeta,
        amountMl.isAcceptableOrUnknown(data['amount_ml']!, _amountMlMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMlMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WaterEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WaterEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      performedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}performed_on'],
      )!,
      minuteOfDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute_of_day'],
      )!,
      amountMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_ml'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
    );
  }

  @override
  $WaterEntriesTable createAlias(String alias) {
    return $WaterEntriesTable(attachedDatabase, alias);
  }
}

class WaterEntry extends DataClass implements Insertable<WaterEntry> {
  final String id;
  final String performedOn;
  final int minuteOfDay;
  final int amountMl;
  final int createdAtMs;
  const WaterEntry({
    required this.id,
    required this.performedOn,
    required this.minuteOfDay,
    required this.amountMl,
    required this.createdAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['performed_on'] = Variable<String>(performedOn);
    map['minute_of_day'] = Variable<int>(minuteOfDay);
    map['amount_ml'] = Variable<int>(amountMl);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    return map;
  }

  WaterEntriesCompanion toCompanion(bool nullToAbsent) {
    return WaterEntriesCompanion(
      id: Value(id),
      performedOn: Value(performedOn),
      minuteOfDay: Value(minuteOfDay),
      amountMl: Value(amountMl),
      createdAtMs: Value(createdAtMs),
    );
  }

  factory WaterEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WaterEntry(
      id: serializer.fromJson<String>(json['id']),
      performedOn: serializer.fromJson<String>(json['performedOn']),
      minuteOfDay: serializer.fromJson<int>(json['minuteOfDay']),
      amountMl: serializer.fromJson<int>(json['amountMl']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'performedOn': serializer.toJson<String>(performedOn),
      'minuteOfDay': serializer.toJson<int>(minuteOfDay),
      'amountMl': serializer.toJson<int>(amountMl),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
    };
  }

  WaterEntry copyWith({
    String? id,
    String? performedOn,
    int? minuteOfDay,
    int? amountMl,
    int? createdAtMs,
  }) => WaterEntry(
    id: id ?? this.id,
    performedOn: performedOn ?? this.performedOn,
    minuteOfDay: minuteOfDay ?? this.minuteOfDay,
    amountMl: amountMl ?? this.amountMl,
    createdAtMs: createdAtMs ?? this.createdAtMs,
  );
  WaterEntry copyWithCompanion(WaterEntriesCompanion data) {
    return WaterEntry(
      id: data.id.present ? data.id.value : this.id,
      performedOn: data.performedOn.present
          ? data.performedOn.value
          : this.performedOn,
      minuteOfDay: data.minuteOfDay.present
          ? data.minuteOfDay.value
          : this.minuteOfDay,
      amountMl: data.amountMl.present ? data.amountMl.value : this.amountMl,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WaterEntry(')
          ..write('id: $id, ')
          ..write('performedOn: $performedOn, ')
          ..write('minuteOfDay: $minuteOfDay, ')
          ..write('amountMl: $amountMl, ')
          ..write('createdAtMs: $createdAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, performedOn, minuteOfDay, amountMl, createdAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WaterEntry &&
          other.id == this.id &&
          other.performedOn == this.performedOn &&
          other.minuteOfDay == this.minuteOfDay &&
          other.amountMl == this.amountMl &&
          other.createdAtMs == this.createdAtMs);
}

class WaterEntriesCompanion extends UpdateCompanion<WaterEntry> {
  final Value<String> id;
  final Value<String> performedOn;
  final Value<int> minuteOfDay;
  final Value<int> amountMl;
  final Value<int> createdAtMs;
  final Value<int> rowid;
  const WaterEntriesCompanion({
    this.id = const Value.absent(),
    this.performedOn = const Value.absent(),
    this.minuteOfDay = const Value.absent(),
    this.amountMl = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WaterEntriesCompanion.insert({
    required String id,
    required String performedOn,
    required int minuteOfDay,
    required int amountMl,
    required int createdAtMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       performedOn = Value(performedOn),
       minuteOfDay = Value(minuteOfDay),
       amountMl = Value(amountMl),
       createdAtMs = Value(createdAtMs);
  static Insertable<WaterEntry> custom({
    Expression<String>? id,
    Expression<String>? performedOn,
    Expression<int>? minuteOfDay,
    Expression<int>? amountMl,
    Expression<int>? createdAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (performedOn != null) 'performed_on': performedOn,
      if (minuteOfDay != null) 'minute_of_day': minuteOfDay,
      if (amountMl != null) 'amount_ml': amountMl,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WaterEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? performedOn,
    Value<int>? minuteOfDay,
    Value<int>? amountMl,
    Value<int>? createdAtMs,
    Value<int>? rowid,
  }) {
    return WaterEntriesCompanion(
      id: id ?? this.id,
      performedOn: performedOn ?? this.performedOn,
      minuteOfDay: minuteOfDay ?? this.minuteOfDay,
      amountMl: amountMl ?? this.amountMl,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (performedOn.present) {
      map['performed_on'] = Variable<String>(performedOn.value);
    }
    if (minuteOfDay.present) {
      map['minute_of_day'] = Variable<int>(minuteOfDay.value);
    }
    if (amountMl.present) {
      map['amount_ml'] = Variable<int>(amountMl.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WaterEntriesCompanion(')
          ..write('id: $id, ')
          ..write('performedOn: $performedOn, ')
          ..write('minuteOfDay: $minuteOfDay, ')
          ..write('amountMl: $amountMl, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PulseWindowsTable extends PulseWindows
    with TableInfo<$PulseWindowsTable, PulseWindow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PulseWindowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activityKindMeta = const VerificationMeta(
    'activityKind',
  );
  @override
  late final GeneratedColumn<String> activityKind = GeneratedColumn<String>(
    'activity_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startAtMsMeta = const VerificationMeta(
    'startAtMs',
  );
  @override
  late final GeneratedColumn<int> startAtMs = GeneratedColumn<int>(
    'start_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endAtMsMeta = const VerificationMeta(
    'endAtMs',
  );
  @override
  late final GeneratedColumn<int> endAtMs = GeneratedColumn<int>(
    'end_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    activityId,
    activityKind,
    startAtMs,
    endAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pulse_windows';
  @override
  VerificationContext validateIntegrity(
    Insertable<PulseWindow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_activityIdMeta);
    }
    if (data.containsKey('activity_kind')) {
      context.handle(
        _activityKindMeta,
        activityKind.isAcceptableOrUnknown(
          data['activity_kind']!,
          _activityKindMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activityKindMeta);
    }
    if (data.containsKey('start_at_ms')) {
      context.handle(
        _startAtMsMeta,
        startAtMs.isAcceptableOrUnknown(data['start_at_ms']!, _startAtMsMeta),
      );
    } else if (isInserting) {
      context.missing(_startAtMsMeta);
    }
    if (data.containsKey('end_at_ms')) {
      context.handle(
        _endAtMsMeta,
        endAtMs.isAcceptableOrUnknown(data['end_at_ms']!, _endAtMsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PulseWindow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PulseWindow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      )!,
      activityKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_kind'],
      )!,
      startAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_at_ms'],
      )!,
      endAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_at_ms'],
      ),
    );
  }

  @override
  $PulseWindowsTable createAlias(String alias) {
    return $PulseWindowsTable(attachedDatabase, alias);
  }
}

class PulseWindow extends DataClass implements Insertable<PulseWindow> {
  final String id;
  final String activityId;
  final String activityKind;
  final int startAtMs;
  final int? endAtMs;
  const PulseWindow({
    required this.id,
    required this.activityId,
    required this.activityKind,
    required this.startAtMs,
    this.endAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['activity_id'] = Variable<String>(activityId);
    map['activity_kind'] = Variable<String>(activityKind);
    map['start_at_ms'] = Variable<int>(startAtMs);
    if (!nullToAbsent || endAtMs != null) {
      map['end_at_ms'] = Variable<int>(endAtMs);
    }
    return map;
  }

  PulseWindowsCompanion toCompanion(bool nullToAbsent) {
    return PulseWindowsCompanion(
      id: Value(id),
      activityId: Value(activityId),
      activityKind: Value(activityKind),
      startAtMs: Value(startAtMs),
      endAtMs: endAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(endAtMs),
    );
  }

  factory PulseWindow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PulseWindow(
      id: serializer.fromJson<String>(json['id']),
      activityId: serializer.fromJson<String>(json['activityId']),
      activityKind: serializer.fromJson<String>(json['activityKind']),
      startAtMs: serializer.fromJson<int>(json['startAtMs']),
      endAtMs: serializer.fromJson<int?>(json['endAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'activityId': serializer.toJson<String>(activityId),
      'activityKind': serializer.toJson<String>(activityKind),
      'startAtMs': serializer.toJson<int>(startAtMs),
      'endAtMs': serializer.toJson<int?>(endAtMs),
    };
  }

  PulseWindow copyWith({
    String? id,
    String? activityId,
    String? activityKind,
    int? startAtMs,
    Value<int?> endAtMs = const Value.absent(),
  }) => PulseWindow(
    id: id ?? this.id,
    activityId: activityId ?? this.activityId,
    activityKind: activityKind ?? this.activityKind,
    startAtMs: startAtMs ?? this.startAtMs,
    endAtMs: endAtMs.present ? endAtMs.value : this.endAtMs,
  );
  PulseWindow copyWithCompanion(PulseWindowsCompanion data) {
    return PulseWindow(
      id: data.id.present ? data.id.value : this.id,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      activityKind: data.activityKind.present
          ? data.activityKind.value
          : this.activityKind,
      startAtMs: data.startAtMs.present ? data.startAtMs.value : this.startAtMs,
      endAtMs: data.endAtMs.present ? data.endAtMs.value : this.endAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PulseWindow(')
          ..write('id: $id, ')
          ..write('activityId: $activityId, ')
          ..write('activityKind: $activityKind, ')
          ..write('startAtMs: $startAtMs, ')
          ..write('endAtMs: $endAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, activityId, activityKind, startAtMs, endAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PulseWindow &&
          other.id == this.id &&
          other.activityId == this.activityId &&
          other.activityKind == this.activityKind &&
          other.startAtMs == this.startAtMs &&
          other.endAtMs == this.endAtMs);
}

class PulseWindowsCompanion extends UpdateCompanion<PulseWindow> {
  final Value<String> id;
  final Value<String> activityId;
  final Value<String> activityKind;
  final Value<int> startAtMs;
  final Value<int?> endAtMs;
  final Value<int> rowid;
  const PulseWindowsCompanion({
    this.id = const Value.absent(),
    this.activityId = const Value.absent(),
    this.activityKind = const Value.absent(),
    this.startAtMs = const Value.absent(),
    this.endAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PulseWindowsCompanion.insert({
    required String id,
    required String activityId,
    required String activityKind,
    required int startAtMs,
    this.endAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       activityId = Value(activityId),
       activityKind = Value(activityKind),
       startAtMs = Value(startAtMs);
  static Insertable<PulseWindow> custom({
    Expression<String>? id,
    Expression<String>? activityId,
    Expression<String>? activityKind,
    Expression<int>? startAtMs,
    Expression<int>? endAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (activityId != null) 'activity_id': activityId,
      if (activityKind != null) 'activity_kind': activityKind,
      if (startAtMs != null) 'start_at_ms': startAtMs,
      if (endAtMs != null) 'end_at_ms': endAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PulseWindowsCompanion copyWith({
    Value<String>? id,
    Value<String>? activityId,
    Value<String>? activityKind,
    Value<int>? startAtMs,
    Value<int?>? endAtMs,
    Value<int>? rowid,
  }) {
    return PulseWindowsCompanion(
      id: id ?? this.id,
      activityId: activityId ?? this.activityId,
      activityKind: activityKind ?? this.activityKind,
      startAtMs: startAtMs ?? this.startAtMs,
      endAtMs: endAtMs ?? this.endAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (activityKind.present) {
      map['activity_kind'] = Variable<String>(activityKind.value);
    }
    if (startAtMs.present) {
      map['start_at_ms'] = Variable<int>(startAtMs.value);
    }
    if (endAtMs.present) {
      map['end_at_ms'] = Variable<int>(endAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PulseWindowsCompanion(')
          ..write('id: $id, ')
          ..write('activityId: $activityId, ')
          ..write('activityKind: $activityKind, ')
          ..write('startAtMs: $startAtMs, ')
          ..write('endAtMs: $endAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalRemindersTable extends LocalReminders
    with TableInfo<$LocalRemindersTable, LocalReminder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalRemindersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _minuteOfDayMeta = const VerificationMeta(
    'minuteOfDay',
  );
  @override
  late final GeneratedColumn<int> minuteOfDay = GeneratedColumn<int>(
    'minute_of_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, enabled, minuteOfDay, updatedAtMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalReminder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('minute_of_day')) {
      context.handle(
        _minuteOfDayMeta,
        minuteOfDay.isAcceptableOrUnknown(
          data['minute_of_day']!,
          _minuteOfDayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_minuteOfDayMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalReminder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalReminder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      minuteOfDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute_of_day'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
    );
  }

  @override
  $LocalRemindersTable createAlias(String alias) {
    return $LocalRemindersTable(attachedDatabase, alias);
  }
}

class LocalReminder extends DataClass implements Insertable<LocalReminder> {
  final String id;
  final bool enabled;
  final int minuteOfDay;
  final int updatedAtMs;
  const LocalReminder({
    required this.id,
    required this.enabled,
    required this.minuteOfDay,
    required this.updatedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['enabled'] = Variable<bool>(enabled);
    map['minute_of_day'] = Variable<int>(minuteOfDay);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  LocalRemindersCompanion toCompanion(bool nullToAbsent) {
    return LocalRemindersCompanion(
      id: Value(id),
      enabled: Value(enabled),
      minuteOfDay: Value(minuteOfDay),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory LocalReminder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalReminder(
      id: serializer.fromJson<String>(json['id']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      minuteOfDay: serializer.fromJson<int>(json['minuteOfDay']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'enabled': serializer.toJson<bool>(enabled),
      'minuteOfDay': serializer.toJson<int>(minuteOfDay),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  LocalReminder copyWith({
    String? id,
    bool? enabled,
    int? minuteOfDay,
    int? updatedAtMs,
  }) => LocalReminder(
    id: id ?? this.id,
    enabled: enabled ?? this.enabled,
    minuteOfDay: minuteOfDay ?? this.minuteOfDay,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
  );
  LocalReminder copyWithCompanion(LocalRemindersCompanion data) {
    return LocalReminder(
      id: data.id.present ? data.id.value : this.id,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      minuteOfDay: data.minuteOfDay.present
          ? data.minuteOfDay.value
          : this.minuteOfDay,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalReminder(')
          ..write('id: $id, ')
          ..write('enabled: $enabled, ')
          ..write('minuteOfDay: $minuteOfDay, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, enabled, minuteOfDay, updatedAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalReminder &&
          other.id == this.id &&
          other.enabled == this.enabled &&
          other.minuteOfDay == this.minuteOfDay &&
          other.updatedAtMs == this.updatedAtMs);
}

class LocalRemindersCompanion extends UpdateCompanion<LocalReminder> {
  final Value<String> id;
  final Value<bool> enabled;
  final Value<int> minuteOfDay;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const LocalRemindersCompanion({
    this.id = const Value.absent(),
    this.enabled = const Value.absent(),
    this.minuteOfDay = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalRemindersCompanion.insert({
    required String id,
    this.enabled = const Value.absent(),
    required int minuteOfDay,
    required int updatedAtMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       minuteOfDay = Value(minuteOfDay),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<LocalReminder> custom({
    Expression<String>? id,
    Expression<bool>? enabled,
    Expression<int>? minuteOfDay,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (enabled != null) 'enabled': enabled,
      if (minuteOfDay != null) 'minute_of_day': minuteOfDay,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalRemindersCompanion copyWith({
    Value<String>? id,
    Value<bool>? enabled,
    Value<int>? minuteOfDay,
    Value<int>? updatedAtMs,
    Value<int>? rowid,
  }) {
    return LocalRemindersCompanion(
      id: id ?? this.id,
      enabled: enabled ?? this.enabled,
      minuteOfDay: minuteOfDay ?? this.minuteOfDay,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (minuteOfDay.present) {
      map['minute_of_day'] = Variable<int>(minuteOfDay.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalRemindersCompanion(')
          ..write('id: $id, ')
          ..write('enabled: $enabled, ')
          ..write('minuteOfDay: $minuteOfDay, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WearReceiptsTable extends WearReceipts
    with TableInfo<$WearReceiptsTable, WearReceipt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WearReceiptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    revision,
    payloadJson,
    sha256,
    state,
    kind,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wear_receipts';
  @override
  VerificationContext validateIntegrity(
    Insertable<WearReceipt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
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
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WearReceipt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WearReceipt(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
    );
  }

  @override
  $WearReceiptsTable createAlias(String alias) {
    return $WearReceiptsTable(attachedDatabase, alias);
  }
}

class WearReceipt extends DataClass implements Insertable<WearReceipt> {
  final String id;
  final int revision;
  final String payloadJson;
  final String sha256;
  final String state;
  final String kind;
  const WearReceipt({
    required this.id,
    required this.revision,
    required this.payloadJson,
    required this.sha256,
    required this.state,
    required this.kind,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['revision'] = Variable<int>(revision);
    map['payload_json'] = Variable<String>(payloadJson);
    map['sha256'] = Variable<String>(sha256);
    map['state'] = Variable<String>(state);
    map['kind'] = Variable<String>(kind);
    return map;
  }

  WearReceiptsCompanion toCompanion(bool nullToAbsent) {
    return WearReceiptsCompanion(
      id: Value(id),
      revision: Value(revision),
      payloadJson: Value(payloadJson),
      sha256: Value(sha256),
      state: Value(state),
      kind: Value(kind),
    );
  }

  factory WearReceipt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WearReceipt(
      id: serializer.fromJson<String>(json['id']),
      revision: serializer.fromJson<int>(json['revision']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      sha256: serializer.fromJson<String>(json['sha256']),
      state: serializer.fromJson<String>(json['state']),
      kind: serializer.fromJson<String>(json['kind']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'revision': serializer.toJson<int>(revision),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'sha256': serializer.toJson<String>(sha256),
      'state': serializer.toJson<String>(state),
      'kind': serializer.toJson<String>(kind),
    };
  }

  WearReceipt copyWith({
    String? id,
    int? revision,
    String? payloadJson,
    String? sha256,
    String? state,
    String? kind,
  }) => WearReceipt(
    id: id ?? this.id,
    revision: revision ?? this.revision,
    payloadJson: payloadJson ?? this.payloadJson,
    sha256: sha256 ?? this.sha256,
    state: state ?? this.state,
    kind: kind ?? this.kind,
  );
  WearReceipt copyWithCompanion(WearReceiptsCompanion data) {
    return WearReceipt(
      id: data.id.present ? data.id.value : this.id,
      revision: data.revision.present ? data.revision.value : this.revision,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      state: data.state.present ? data.state.value : this.state,
      kind: data.kind.present ? data.kind.value : this.kind,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WearReceipt(')
          ..write('id: $id, ')
          ..write('revision: $revision, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('sha256: $sha256, ')
          ..write('state: $state, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, revision, payloadJson, sha256, state, kind);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WearReceipt &&
          other.id == this.id &&
          other.revision == this.revision &&
          other.payloadJson == this.payloadJson &&
          other.sha256 == this.sha256 &&
          other.state == this.state &&
          other.kind == this.kind);
}

class WearReceiptsCompanion extends UpdateCompanion<WearReceipt> {
  final Value<String> id;
  final Value<int> revision;
  final Value<String> payloadJson;
  final Value<String> sha256;
  final Value<String> state;
  final Value<String> kind;
  final Value<int> rowid;
  const WearReceiptsCompanion({
    this.id = const Value.absent(),
    this.revision = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.state = const Value.absent(),
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WearReceiptsCompanion.insert({
    required String id,
    required int revision,
    required String payloadJson,
    required String sha256,
    required String state,
    required String kind,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       revision = Value(revision),
       payloadJson = Value(payloadJson),
       sha256 = Value(sha256),
       state = Value(state),
       kind = Value(kind);
  static Insertable<WearReceipt> custom({
    Expression<String>? id,
    Expression<int>? revision,
    Expression<String>? payloadJson,
    Expression<String>? sha256,
    Expression<String>? state,
    Expression<String>? kind,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (revision != null) 'revision': revision,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (sha256 != null) 'sha256': sha256,
      if (state != null) 'state': state,
      if (kind != null) 'kind': kind,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WearReceiptsCompanion copyWith({
    Value<String>? id,
    Value<int>? revision,
    Value<String>? payloadJson,
    Value<String>? sha256,
    Value<String>? state,
    Value<String>? kind,
    Value<int>? rowid,
  }) {
    return WearReceiptsCompanion(
      id: id ?? this.id,
      revision: revision ?? this.revision,
      payloadJson: payloadJson ?? this.payloadJson,
      sha256: sha256 ?? this.sha256,
      state: state ?? this.state,
      kind: kind ?? this.kind,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WearReceiptsCompanion(')
          ..write('id: $id, ')
          ..write('revision: $revision, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('sha256: $sha256, ')
          ..write('state: $state, ')
          ..write('kind: $kind, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $WorkoutSessionsTable workoutSessions = $WorkoutSessionsTable(
    this,
  );
  late final $ExerciseCatalogTable exerciseCatalog = $ExerciseCatalogTable(
    this,
  );
  late final $SessionExercisesTable sessionExercises = $SessionExercisesTable(
    this,
  );
  late final $WorkoutSetsTable workoutSets = $WorkoutSetsTable(this);
  late final $LocalMetadataTable localMetadata = $LocalMetadataTable(this);
  late final $PendingOperationsTable pendingOperations =
      $PendingOperationsTable(this);
  late final $RunSessionsTable runSessions = $RunSessionsTable(this);
  late final $RunPointsTable runPoints = $RunPointsTable(this);
  late final $MealMenusTable mealMenus = $MealMenusTable(this);
  late final $MealEntriesTable mealEntries = $MealEntriesTable(this);
  late final $HeartSamplesTable heartSamples = $HeartSamplesTable(this);
  late final $HealthRecordsTable healthRecords = $HealthRecordsTable(this);
  late final $HealthImportJobsTable healthImportJobs = $HealthImportJobsTable(
    this,
  );
  late final $HealthImportStagingTable healthImportStaging =
      $HealthImportStagingTable(this);
  late final $HealthHeartSamplesTable healthHeartSamples =
      $HealthHeartSamplesTable(this);
  late final $PersonalPreferencesTable personalPreferences =
      $PersonalPreferencesTable(this);
  late final $BodyMeasurementsTable bodyMeasurements = $BodyMeasurementsTable(
    this,
  );
  late final $SleepEntriesTable sleepEntries = $SleepEntriesTable(this);
  late final $WorkoutRoutinesTable workoutRoutines = $WorkoutRoutinesTable(
    this,
  );
  late final $RoutineExercisesTable routineExercises = $RoutineExercisesTable(
    this,
  );
  late final $FoodsTable foods = $FoodsTable(this);
  late final $WaterEntriesTable waterEntries = $WaterEntriesTable(this);
  late final $PulseWindowsTable pulseWindows = $PulseWindowsTable(this);
  late final $LocalRemindersTable localReminders = $LocalRemindersTable(this);
  late final $WearReceiptsTable wearReceipts = $WearReceiptsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    workoutSessions,
    exerciseCatalog,
    sessionExercises,
    workoutSets,
    localMetadata,
    pendingOperations,
    runSessions,
    runPoints,
    mealMenus,
    mealEntries,
    heartSamples,
    healthRecords,
    healthImportJobs,
    healthImportStaging,
    healthHeartSamples,
    personalPreferences,
    bodyMeasurements,
    sleepEntries,
    workoutRoutines,
    routineExercises,
    foods,
    waterEntries,
    pulseWindows,
    localReminders,
    wearReceipts,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'health_records',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('health_heart_samples', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$WorkoutSessionsTableCreateCompanionBuilder =
    WorkoutSessionsCompanion Function({
      required String id,
      required String title,
      required String status,
      required int startedAtMs,
      required int startedOffsetMinutes,
      Value<int?> completedAtMs,
      required int createdAtMs,
      required int updatedAtMs,
      required int revision,
      required String originDeviceId,
      Value<String> performedOn,
      Value<String> focus,
      Value<int> elapsedMs,
      Value<int?> timerStartedAtMs,
      Value<int?> deletedAtMs,
      Value<String?> routineId,
      Value<int> rowid,
    });
typedef $$WorkoutSessionsTableUpdateCompanionBuilder =
    WorkoutSessionsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> status,
      Value<int> startedAtMs,
      Value<int> startedOffsetMinutes,
      Value<int?> completedAtMs,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int> revision,
      Value<String> originDeviceId,
      Value<String> performedOn,
      Value<String> focus,
      Value<int> elapsedMs,
      Value<int?> timerStartedAtMs,
      Value<int?> deletedAtMs,
      Value<String?> routineId,
      Value<int> rowid,
    });

final class $$WorkoutSessionsTableReferences
    extends
        BaseReferences<_$AppDatabase, $WorkoutSessionsTable, WorkoutSession> {
  $$WorkoutSessionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$SessionExercisesTable, List<SessionExercise>>
  _sessionExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessionExercises,
    aliasName: 'workout_sessions__id__session_exercises__session_id',
  );

  $$SessionExercisesTableProcessedTableManager get sessionExercisesRefs {
    final manager = $$SessionExercisesTableTableManager(
      $_db,
      $_db.sessionExercises,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sessionExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PendingOperationsTable, List<PendingOperation>>
  _pendingOperationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.pendingOperations,
        aliasName: 'workout_sessions__id__pending_operations__session_id',
      );

  $$PendingOperationsTableProcessedTableManager get pendingOperationsRefs {
    final manager = $$PendingOperationsTableTableManager(
      $_db,
      $_db.pendingOperations,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pendingOperationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTable> {
  $$WorkoutSessionsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedOffsetMinutes => $composableBuilder(
    column: $table.startedOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAtMs => $composableBuilder(
    column: $table.completedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get performedOn => $composableBuilder(
    column: $table.performedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get focus => $composableBuilder(
    column: $table.focus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elapsedMs => $composableBuilder(
    column: $table.elapsedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timerStartedAtMs => $composableBuilder(
    column: $table.timerStartedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> sessionExercisesRefs(
    Expression<bool> Function($$SessionExercisesTableFilterComposer f) f,
  ) {
    final $$SessionExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableFilterComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pendingOperationsRefs(
    Expression<bool> Function($$PendingOperationsTableFilterComposer f) f,
  ) {
    final $$PendingOperationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pendingOperations,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PendingOperationsTableFilterComposer(
            $db: $db,
            $table: $db.pendingOperations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTable> {
  $$WorkoutSessionsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedOffsetMinutes => $composableBuilder(
    column: $table.startedOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAtMs => $composableBuilder(
    column: $table.completedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get performedOn => $composableBuilder(
    column: $table.performedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get focus => $composableBuilder(
    column: $table.focus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elapsedMs => $composableBuilder(
    column: $table.elapsedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timerStartedAtMs => $composableBuilder(
    column: $table.timerStartedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkoutSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTable> {
  $$WorkoutSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startedOffsetMinutes => $composableBuilder(
    column: $table.startedOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completedAtMs => $composableBuilder(
    column: $table.completedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get originDeviceId => $composableBuilder(
    column: $table.originDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get performedOn => $composableBuilder(
    column: $table.performedOn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get focus =>
      $composableBuilder(column: $table.focus, builder: (column) => column);

  GeneratedColumn<int> get elapsedMs =>
      $composableBuilder(column: $table.elapsedMs, builder: (column) => column);

  GeneratedColumn<int> get timerStartedAtMs => $composableBuilder(
    column: $table.timerStartedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get routineId =>
      $composableBuilder(column: $table.routineId, builder: (column) => column);

  Expression<T> sessionExercisesRefs<T extends Object>(
    Expression<T> Function($$SessionExercisesTableAnnotationComposer a) f,
  ) {
    final $$SessionExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pendingOperationsRefs<T extends Object>(
    Expression<T> Function($$PendingOperationsTableAnnotationComposer a) f,
  ) {
    final $$PendingOperationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pendingOperations,
          getReferencedColumn: (t) => t.sessionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PendingOperationsTableAnnotationComposer(
                $db: $db,
                $table: $db.pendingOperations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$WorkoutSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutSessionsTable,
          WorkoutSession,
          $$WorkoutSessionsTableFilterComposer,
          $$WorkoutSessionsTableOrderingComposer,
          $$WorkoutSessionsTableAnnotationComposer,
          $$WorkoutSessionsTableCreateCompanionBuilder,
          $$WorkoutSessionsTableUpdateCompanionBuilder,
          (WorkoutSession, $$WorkoutSessionsTableReferences),
          WorkoutSession,
          PrefetchHooks Function({
            bool sessionExercisesRefs,
            bool pendingOperationsRefs,
          })
        > {
  $$WorkoutSessionsTableTableManager(
    _$AppDatabase db,
    $WorkoutSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> startedAtMs = const Value.absent(),
                Value<int> startedOffsetMinutes = const Value.absent(),
                Value<int?> completedAtMs = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> originDeviceId = const Value.absent(),
                Value<String> performedOn = const Value.absent(),
                Value<String> focus = const Value.absent(),
                Value<int> elapsedMs = const Value.absent(),
                Value<int?> timerStartedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<String?> routineId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSessionsCompanion(
                id: id,
                title: title,
                status: status,
                startedAtMs: startedAtMs,
                startedOffsetMinutes: startedOffsetMinutes,
                completedAtMs: completedAtMs,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                revision: revision,
                originDeviceId: originDeviceId,
                performedOn: performedOn,
                focus: focus,
                elapsedMs: elapsedMs,
                timerStartedAtMs: timerStartedAtMs,
                deletedAtMs: deletedAtMs,
                routineId: routineId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String status,
                required int startedAtMs,
                required int startedOffsetMinutes,
                Value<int?> completedAtMs = const Value.absent(),
                required int createdAtMs,
                required int updatedAtMs,
                required int revision,
                required String originDeviceId,
                Value<String> performedOn = const Value.absent(),
                Value<String> focus = const Value.absent(),
                Value<int> elapsedMs = const Value.absent(),
                Value<int?> timerStartedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<String?> routineId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSessionsCompanion.insert(
                id: id,
                title: title,
                status: status,
                startedAtMs: startedAtMs,
                startedOffsetMinutes: startedOffsetMinutes,
                completedAtMs: completedAtMs,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                revision: revision,
                originDeviceId: originDeviceId,
                performedOn: performedOn,
                focus: focus,
                elapsedMs: elapsedMs,
                timerStartedAtMs: timerStartedAtMs,
                deletedAtMs: deletedAtMs,
                routineId: routineId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutSessionsTable, WorkoutSession>(table),
                  $$WorkoutSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({sessionExercisesRefs = false, pendingOperationsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sessionExercisesRefs) db.sessionExercises,
                    if (pendingOperationsRefs) db.pendingOperations,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sessionExercisesRefs)
                        await $_getPrefetchedData<
                          WorkoutSession,
                          $WorkoutSessionsTable,
                          SessionExercise
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutSessionsTableReferences
                              ._sessionExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionExercisesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.sessionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (pendingOperationsRefs)
                        await $_getPrefetchedData<
                          WorkoutSession,
                          $WorkoutSessionsTable,
                          PendingOperation
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutSessionsTableReferences
                              ._pendingOperationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).pendingOperationsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.sessionId == item.id,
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

typedef $$WorkoutSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutSessionsTable,
      WorkoutSession,
      $$WorkoutSessionsTableFilterComposer,
      $$WorkoutSessionsTableOrderingComposer,
      $$WorkoutSessionsTableAnnotationComposer,
      $$WorkoutSessionsTableCreateCompanionBuilder,
      $$WorkoutSessionsTableUpdateCompanionBuilder,
      (WorkoutSession, $$WorkoutSessionsTableReferences),
      WorkoutSession,
      PrefetchHooks Function({
        bool sessionExercisesRefs,
        bool pendingOperationsRefs,
      })
    >;
typedef $$ExerciseCatalogTableCreateCompanionBuilder =
    ExerciseCatalogCompanion Function({
      required String id,
      required String name,
      required String normalizedName,
      required String muscleGroup,
      Value<int> rowid,
    });
typedef $$ExerciseCatalogTableUpdateCompanionBuilder =
    ExerciseCatalogCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> normalizedName,
      Value<String> muscleGroup,
      Value<int> rowid,
    });

final class $$ExerciseCatalogTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ExerciseCatalogTable,
          ExerciseCatalogData
        > {
  $$ExerciseCatalogTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$SessionExercisesTable, List<SessionExercise>>
  _sessionExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessionExercises,
    aliasName: 'exercise_catalog__id__session_exercises__catalog_exercise_id',
  );

  $$SessionExercisesTableProcessedTableManager get sessionExercisesRefs {
    final manager =
        $$SessionExercisesTableTableManager($_db, $_db.sessionExercises).filter(
          (f) => f.catalogExerciseId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _sessionExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExerciseCatalogTableFilterComposer
    extends Composer<_$AppDatabase, $ExerciseCatalogTable> {
  $$ExerciseCatalogTableFilterComposer({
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

  ColumnFilters<String> get muscleGroup => $composableBuilder(
    column: $table.muscleGroup,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> sessionExercisesRefs(
    Expression<bool> Function($$SessionExercisesTableFilterComposer f) f,
  ) {
    final $$SessionExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.catalogExerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableFilterComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExerciseCatalogTableOrderingComposer
    extends Composer<_$AppDatabase, $ExerciseCatalogTable> {
  $$ExerciseCatalogTableOrderingComposer({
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

  ColumnOrderings<String> get muscleGroup => $composableBuilder(
    column: $table.muscleGroup,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExerciseCatalogTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExerciseCatalogTable> {
  $$ExerciseCatalogTableAnnotationComposer({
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

  GeneratedColumn<String> get muscleGroup => $composableBuilder(
    column: $table.muscleGroup,
    builder: (column) => column,
  );

  Expression<T> sessionExercisesRefs<T extends Object>(
    Expression<T> Function($$SessionExercisesTableAnnotationComposer a) f,
  ) {
    final $$SessionExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.catalogExerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExerciseCatalogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExerciseCatalogTable,
          ExerciseCatalogData,
          $$ExerciseCatalogTableFilterComposer,
          $$ExerciseCatalogTableOrderingComposer,
          $$ExerciseCatalogTableAnnotationComposer,
          $$ExerciseCatalogTableCreateCompanionBuilder,
          $$ExerciseCatalogTableUpdateCompanionBuilder,
          (ExerciseCatalogData, $$ExerciseCatalogTableReferences),
          ExerciseCatalogData,
          PrefetchHooks Function({bool sessionExercisesRefs})
        > {
  $$ExerciseCatalogTableTableManager(
    _$AppDatabase db,
    $ExerciseCatalogTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExerciseCatalogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExerciseCatalogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExerciseCatalogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> normalizedName = const Value.absent(),
                Value<String> muscleGroup = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExerciseCatalogCompanion(
                id: id,
                name: name,
                normalizedName: normalizedName,
                muscleGroup: muscleGroup,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String normalizedName,
                required String muscleGroup,
                Value<int> rowid = const Value.absent(),
              }) => ExerciseCatalogCompanion.insert(
                id: id,
                name: name,
                normalizedName: normalizedName,
                muscleGroup: muscleGroup,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExerciseCatalogTable, ExerciseCatalogData>(
                    table,
                  ),
                  $$ExerciseCatalogTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionExercisesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (sessionExercisesRefs) db.sessionExercises,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (sessionExercisesRefs)
                    await $_getPrefetchedData<
                      ExerciseCatalogData,
                      $ExerciseCatalogTable,
                      SessionExercise
                    >(
                      currentTable: table,
                      referencedTable: $$ExerciseCatalogTableReferences
                          ._sessionExercisesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ExerciseCatalogTableReferences(
                            db,
                            table,
                            p0,
                          ).sessionExercisesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.catalogExerciseId == item.id,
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

typedef $$ExerciseCatalogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExerciseCatalogTable,
      ExerciseCatalogData,
      $$ExerciseCatalogTableFilterComposer,
      $$ExerciseCatalogTableOrderingComposer,
      $$ExerciseCatalogTableAnnotationComposer,
      $$ExerciseCatalogTableCreateCompanionBuilder,
      $$ExerciseCatalogTableUpdateCompanionBuilder,
      (ExerciseCatalogData, $$ExerciseCatalogTableReferences),
      ExerciseCatalogData,
      PrefetchHooks Function({bool sessionExercisesRefs})
    >;
typedef $$SessionExercisesTableCreateCompanionBuilder =
    SessionExercisesCompanion Function({
      required String id,
      required String sessionId,
      required String name,
      required int position,
      required int createdAtMs,
      Value<String> muscleGroup,
      Value<String?> catalogExerciseId,
      Value<int?> targetSets,
      Value<int?> targetReps,
      Value<int?> defaultMilliLb,
      Value<int> rowid,
    });
typedef $$SessionExercisesTableUpdateCompanionBuilder =
    SessionExercisesCompanion Function({
      Value<String> id,
      Value<String> sessionId,
      Value<String> name,
      Value<int> position,
      Value<int> createdAtMs,
      Value<String> muscleGroup,
      Value<String?> catalogExerciseId,
      Value<int?> targetSets,
      Value<int?> targetReps,
      Value<int?> defaultMilliLb,
      Value<int> rowid,
    });

final class $$SessionExercisesTableReferences
    extends
        BaseReferences<_$AppDatabase, $SessionExercisesTable, SessionExercise> {
  $$SessionExercisesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutSessionsTable _sessionIdTable(_$AppDatabase db) => db
      .workoutSessions
      .createAlias('session_exercises__session_id__workout_sessions__id');

  $$WorkoutSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$WorkoutSessionsTableTableManager(
      $_db,
      $_db.workoutSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExerciseCatalogTable _catalogExerciseIdTable(_$AppDatabase db) =>
      db.exerciseCatalog.createAlias(
        'session_exercises__catalog_exercise_id__exercise_catalog__id',
      );

  $$ExerciseCatalogTableProcessedTableManager? get catalogExerciseId {
    final $_column = $_itemColumn<String>('catalog_exercise_id');
    if ($_column == null) return null;
    final manager = $$ExerciseCatalogTableTableManager(
      $_db,
      $_db.exerciseCatalog,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_catalogExerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$WorkoutSetsTable, List<WorkoutSet>>
  _workoutSetsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.workoutSets,
    aliasName: 'session_exercises__id__workout_sets__exercise_id',
  );

  $$WorkoutSetsTableProcessedTableManager get workoutSetsRefs {
    final manager = $$WorkoutSetsTableTableManager(
      $_db,
      $_db.workoutSets,
    ).filter((f) => f.exerciseId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_workoutSetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SessionExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $SessionExercisesTable> {
  $$SessionExercisesTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get muscleGroup => $composableBuilder(
    column: $table.muscleGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetSets => $composableBuilder(
    column: $table.targetSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultMilliLb => $composableBuilder(
    column: $table.defaultMilliLb,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutSessionsTableFilterComposer get sessionId {
    final $$WorkoutSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableFilterComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExerciseCatalogTableFilterComposer get catalogExerciseId {
    final $$ExerciseCatalogTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.catalogExerciseId,
      referencedTable: $db.exerciseCatalog,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExerciseCatalogTableFilterComposer(
            $db: $db,
            $table: $db.exerciseCatalog,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> workoutSetsRefs(
    Expression<bool> Function($$WorkoutSetsTableFilterComposer f) f,
  ) {
    final $$WorkoutSetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutSets,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSetsTableFilterComposer(
            $db: $db,
            $table: $db.workoutSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionExercisesTable> {
  $$SessionExercisesTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get muscleGroup => $composableBuilder(
    column: $table.muscleGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetSets => $composableBuilder(
    column: $table.targetSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultMilliLb => $composableBuilder(
    column: $table.defaultMilliLb,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutSessionsTableOrderingComposer get sessionId {
    final $$WorkoutSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExerciseCatalogTableOrderingComposer get catalogExerciseId {
    final $$ExerciseCatalogTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.catalogExerciseId,
      referencedTable: $db.exerciseCatalog,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExerciseCatalogTableOrderingComposer(
            $db: $db,
            $table: $db.exerciseCatalog,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionExercisesTable> {
  $$SessionExercisesTableAnnotationComposer({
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

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get muscleGroup => $composableBuilder(
    column: $table.muscleGroup,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetSets => $composableBuilder(
    column: $table.targetSets,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultMilliLb => $composableBuilder(
    column: $table.defaultMilliLb,
    builder: (column) => column,
  );

  $$WorkoutSessionsTableAnnotationComposer get sessionId {
    final $$WorkoutSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExerciseCatalogTableAnnotationComposer get catalogExerciseId {
    final $$ExerciseCatalogTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.catalogExerciseId,
      referencedTable: $db.exerciseCatalog,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExerciseCatalogTableAnnotationComposer(
            $db: $db,
            $table: $db.exerciseCatalog,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> workoutSetsRefs<T extends Object>(
    Expression<T> Function($$WorkoutSetsTableAnnotationComposer a) f,
  ) {
    final $$WorkoutSetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutSets,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSetsTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionExercisesTable,
          SessionExercise,
          $$SessionExercisesTableFilterComposer,
          $$SessionExercisesTableOrderingComposer,
          $$SessionExercisesTableAnnotationComposer,
          $$SessionExercisesTableCreateCompanionBuilder,
          $$SessionExercisesTableUpdateCompanionBuilder,
          (SessionExercise, $$SessionExercisesTableReferences),
          SessionExercise,
          PrefetchHooks Function({
            bool sessionId,
            bool catalogExerciseId,
            bool workoutSetsRefs,
          })
        > {
  $$SessionExercisesTableTableManager(
    _$AppDatabase db,
    $SessionExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<String> muscleGroup = const Value.absent(),
                Value<String?> catalogExerciseId = const Value.absent(),
                Value<int?> targetSets = const Value.absent(),
                Value<int?> targetReps = const Value.absent(),
                Value<int?> defaultMilliLb = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionExercisesCompanion(
                id: id,
                sessionId: sessionId,
                name: name,
                position: position,
                createdAtMs: createdAtMs,
                muscleGroup: muscleGroup,
                catalogExerciseId: catalogExerciseId,
                targetSets: targetSets,
                targetReps: targetReps,
                defaultMilliLb: defaultMilliLb,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                required String name,
                required int position,
                required int createdAtMs,
                Value<String> muscleGroup = const Value.absent(),
                Value<String?> catalogExerciseId = const Value.absent(),
                Value<int?> targetSets = const Value.absent(),
                Value<int?> targetReps = const Value.absent(),
                Value<int?> defaultMilliLb = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionExercisesCompanion.insert(
                id: id,
                sessionId: sessionId,
                name: name,
                position: position,
                createdAtMs: createdAtMs,
                muscleGroup: muscleGroup,
                catalogExerciseId: catalogExerciseId,
                targetSets: targetSets,
                targetReps: targetReps,
                defaultMilliLb: defaultMilliLb,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionExercisesTable, SessionExercise>(table),
                  $$SessionExercisesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                sessionId = false,
                catalogExerciseId = false,
                workoutSetsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (workoutSetsRefs) db.workoutSets,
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
                        if (sessionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sessionId,
                            referencedTable: $$SessionExercisesTableReferences
                                ._sessionIdTable(db),
                            referencedColumn: $$SessionExercisesTableReferences
                                ._sessionIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (catalogExerciseId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.catalogExerciseId,
                            referencedTable: $$SessionExercisesTableReferences
                                ._catalogExerciseIdTable(db),
                            referencedColumn: $$SessionExercisesTableReferences
                                ._catalogExerciseIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (workoutSetsRefs)
                        await $_getPrefetchedData<
                          SessionExercise,
                          $SessionExercisesTable,
                          WorkoutSet
                        >(
                          currentTable: table,
                          referencedTable: $$SessionExercisesTableReferences
                              ._workoutSetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionExercisesTableReferences(
                                db,
                                table,
                                p0,
                              ).workoutSetsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.exerciseId == item.id,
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

typedef $$SessionExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionExercisesTable,
      SessionExercise,
      $$SessionExercisesTableFilterComposer,
      $$SessionExercisesTableOrderingComposer,
      $$SessionExercisesTableAnnotationComposer,
      $$SessionExercisesTableCreateCompanionBuilder,
      $$SessionExercisesTableUpdateCompanionBuilder,
      (SessionExercise, $$SessionExercisesTableReferences),
      SessionExercise,
      PrefetchHooks Function({
        bool sessionId,
        bool catalogExerciseId,
        bool workoutSetsRefs,
      })
    >;
typedef $$WorkoutSetsTableCreateCompanionBuilder =
    WorkoutSetsCompanion Function({
      required String id,
      required String exerciseId,
      required int position,
      required int repetitions,
      required int weightGrams,
      required int recordedAtMs,
      Value<int?> weightMilliLb,
      Value<int> rowid,
    });
typedef $$WorkoutSetsTableUpdateCompanionBuilder =
    WorkoutSetsCompanion Function({
      Value<String> id,
      Value<String> exerciseId,
      Value<int> position,
      Value<int> repetitions,
      Value<int> weightGrams,
      Value<int> recordedAtMs,
      Value<int?> weightMilliLb,
      Value<int> rowid,
    });

final class $$WorkoutSetsTableReferences
    extends BaseReferences<_$AppDatabase, $WorkoutSetsTable, WorkoutSet> {
  $$WorkoutSetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SessionExercisesTable _exerciseIdTable(_$AppDatabase db) => db
      .sessionExercises
      .createAlias('workout_sets__exercise_id__session_exercises__id');

  $$SessionExercisesTableProcessedTableManager get exerciseId {
    final $_column = $_itemColumn<String>('exercise_id')!;

    final manager = $$SessionExercisesTableTableManager(
      $_db,
      $_db.sessionExercises,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_exerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WorkoutSetsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutSetsTable> {
  $$WorkoutSetsTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repetitions => $composableBuilder(
    column: $table.repetitions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weightGrams => $composableBuilder(
    column: $table.weightGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordedAtMs => $composableBuilder(
    column: $table.recordedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weightMilliLb => $composableBuilder(
    column: $table.weightMilliLb,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionExercisesTableFilterComposer get exerciseId {
    final $$SessionExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableFilterComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutSetsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutSetsTable> {
  $$WorkoutSetsTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repetitions => $composableBuilder(
    column: $table.repetitions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weightGrams => $composableBuilder(
    column: $table.weightGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordedAtMs => $composableBuilder(
    column: $table.recordedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weightMilliLb => $composableBuilder(
    column: $table.weightMilliLb,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionExercisesTableOrderingComposer get exerciseId {
    final $$SessionExercisesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableOrderingComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutSetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutSetsTable> {
  $$WorkoutSetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get repetitions => $composableBuilder(
    column: $table.repetitions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weightGrams => $composableBuilder(
    column: $table.weightGrams,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recordedAtMs => $composableBuilder(
    column: $table.recordedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weightMilliLb => $composableBuilder(
    column: $table.weightMilliLb,
    builder: (column) => column,
  );

  $$SessionExercisesTableAnnotationComposer get exerciseId {
    final $$SessionExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutSetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutSetsTable,
          WorkoutSet,
          $$WorkoutSetsTableFilterComposer,
          $$WorkoutSetsTableOrderingComposer,
          $$WorkoutSetsTableAnnotationComposer,
          $$WorkoutSetsTableCreateCompanionBuilder,
          $$WorkoutSetsTableUpdateCompanionBuilder,
          (WorkoutSet, $$WorkoutSetsTableReferences),
          WorkoutSet,
          PrefetchHooks Function({bool exerciseId})
        > {
  $$WorkoutSetsTableTableManager(_$AppDatabase db, $WorkoutSetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutSetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutSetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutSetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> repetitions = const Value.absent(),
                Value<int> weightGrams = const Value.absent(),
                Value<int> recordedAtMs = const Value.absent(),
                Value<int?> weightMilliLb = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSetsCompanion(
                id: id,
                exerciseId: exerciseId,
                position: position,
                repetitions: repetitions,
                weightGrams: weightGrams,
                recordedAtMs: recordedAtMs,
                weightMilliLb: weightMilliLb,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String exerciseId,
                required int position,
                required int repetitions,
                required int weightGrams,
                required int recordedAtMs,
                Value<int?> weightMilliLb = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSetsCompanion.insert(
                id: id,
                exerciseId: exerciseId,
                position: position,
                repetitions: repetitions,
                weightGrams: weightGrams,
                recordedAtMs: recordedAtMs,
                weightMilliLb: weightMilliLb,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutSetsTable, WorkoutSet>(table),
                  $$WorkoutSetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({exerciseId = false}) {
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
                    if (exerciseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.exerciseId,
                        referencedTable: $$WorkoutSetsTableReferences
                            ._exerciseIdTable(db),
                        referencedColumn: $$WorkoutSetsTableReferences
                            ._exerciseIdTable(db)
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

typedef $$WorkoutSetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutSetsTable,
      WorkoutSet,
      $$WorkoutSetsTableFilterComposer,
      $$WorkoutSetsTableOrderingComposer,
      $$WorkoutSetsTableAnnotationComposer,
      $$WorkoutSetsTableCreateCompanionBuilder,
      $$WorkoutSetsTableUpdateCompanionBuilder,
      (WorkoutSet, $$WorkoutSetsTableReferences),
      WorkoutSet,
      PrefetchHooks Function({bool exerciseId})
    >;
typedef $$LocalMetadataTableCreateCompanionBuilder =
    LocalMetadataCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$LocalMetadataTableUpdateCompanionBuilder =
    LocalMetadataCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$LocalMetadataTableFilterComposer
    extends Composer<_$AppDatabase, $LocalMetadataTable> {
  $$LocalMetadataTableFilterComposer({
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

class $$LocalMetadataTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalMetadataTable> {
  $$LocalMetadataTableOrderingComposer({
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

class $$LocalMetadataTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalMetadataTable> {
  $$LocalMetadataTableAnnotationComposer({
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

class $$LocalMetadataTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalMetadataTable,
          LocalMetadataData,
          $$LocalMetadataTableFilterComposer,
          $$LocalMetadataTableOrderingComposer,
          $$LocalMetadataTableAnnotationComposer,
          $$LocalMetadataTableCreateCompanionBuilder,
          $$LocalMetadataTableUpdateCompanionBuilder,
          (
            LocalMetadataData,
            BaseReferences<
              _$AppDatabase,
              $LocalMetadataTable,
              LocalMetadataData
            >,
          ),
          LocalMetadataData,
          PrefetchHooks Function()
        > {
  $$LocalMetadataTableTableManager(_$AppDatabase db, $LocalMetadataTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalMetadataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalMetadataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalMetadataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => LocalMetadataCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => LocalMetadataCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalMetadataTable, LocalMetadataData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalMetadataTable,
                    LocalMetadataData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalMetadataTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalMetadataTable,
      LocalMetadataData,
      $$LocalMetadataTableFilterComposer,
      $$LocalMetadataTableOrderingComposer,
      $$LocalMetadataTableAnnotationComposer,
      $$LocalMetadataTableCreateCompanionBuilder,
      $$LocalMetadataTableUpdateCompanionBuilder,
      (
        LocalMetadataData,
        BaseReferences<_$AppDatabase, $LocalMetadataTable, LocalMetadataData>,
      ),
      LocalMetadataData,
      PrefetchHooks Function()
    >;
typedef $$PendingOperationsTableCreateCompanionBuilder =
    PendingOperationsCompanion Function({
      required String id,
      required String sessionId,
      required int baseRevision,
      required int revision,
      required int createdAtMs,
      required String payloadJson,
      required String payloadSha256,
      Value<int> rowid,
    });
typedef $$PendingOperationsTableUpdateCompanionBuilder =
    PendingOperationsCompanion Function({
      Value<String> id,
      Value<String> sessionId,
      Value<int> baseRevision,
      Value<int> revision,
      Value<int> createdAtMs,
      Value<String> payloadJson,
      Value<String> payloadSha256,
      Value<int> rowid,
    });

final class $$PendingOperationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PendingOperationsTable,
          PendingOperation
        > {
  $$PendingOperationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutSessionsTable _sessionIdTable(_$AppDatabase db) => db
      .workoutSessions
      .createAlias('pending_operations__session_id__workout_sessions__id');

  $$WorkoutSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$WorkoutSessionsTableTableManager(
      $_db,
      $_db.workoutSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PendingOperationsTableFilterComposer
    extends Composer<_$AppDatabase, $PendingOperationsTable> {
  $$PendingOperationsTableFilterComposer({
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

  ColumnFilters<int> get baseRevision => $composableBuilder(
    column: $table.baseRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadSha256 => $composableBuilder(
    column: $table.payloadSha256,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutSessionsTableFilterComposer get sessionId {
    final $$WorkoutSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableFilterComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PendingOperationsTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingOperationsTable> {
  $$PendingOperationsTableOrderingComposer({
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

  ColumnOrderings<int> get baseRevision => $composableBuilder(
    column: $table.baseRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadSha256 => $composableBuilder(
    column: $table.payloadSha256,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutSessionsTableOrderingComposer get sessionId {
    final $$WorkoutSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PendingOperationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingOperationsTable> {
  $$PendingOperationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get baseRevision => $composableBuilder(
    column: $table.baseRevision,
    builder: (column) => column,
  );

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadSha256 => $composableBuilder(
    column: $table.payloadSha256,
    builder: (column) => column,
  );

  $$WorkoutSessionsTableAnnotationComposer get sessionId {
    final $$WorkoutSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PendingOperationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingOperationsTable,
          PendingOperation,
          $$PendingOperationsTableFilterComposer,
          $$PendingOperationsTableOrderingComposer,
          $$PendingOperationsTableAnnotationComposer,
          $$PendingOperationsTableCreateCompanionBuilder,
          $$PendingOperationsTableUpdateCompanionBuilder,
          (PendingOperation, $$PendingOperationsTableReferences),
          PendingOperation,
          PrefetchHooks Function({bool sessionId})
        > {
  $$PendingOperationsTableTableManager(
    _$AppDatabase db,
    $PendingOperationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingOperationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingOperationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingOperationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<int> baseRevision = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String> payloadSha256 = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingOperationsCompanion(
                id: id,
                sessionId: sessionId,
                baseRevision: baseRevision,
                revision: revision,
                createdAtMs: createdAtMs,
                payloadJson: payloadJson,
                payloadSha256: payloadSha256,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                required int baseRevision,
                required int revision,
                required int createdAtMs,
                required String payloadJson,
                required String payloadSha256,
                Value<int> rowid = const Value.absent(),
              }) => PendingOperationsCompanion.insert(
                id: id,
                sessionId: sessionId,
                baseRevision: baseRevision,
                revision: revision,
                createdAtMs: createdAtMs,
                payloadJson: payloadJson,
                payloadSha256: payloadSha256,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendingOperationsTable, PendingOperation>(table),
                  $$PendingOperationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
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
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$PendingOperationsTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$PendingOperationsTableReferences
                            ._sessionIdTable(db)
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

typedef $$PendingOperationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingOperationsTable,
      PendingOperation,
      $$PendingOperationsTableFilterComposer,
      $$PendingOperationsTableOrderingComposer,
      $$PendingOperationsTableAnnotationComposer,
      $$PendingOperationsTableCreateCompanionBuilder,
      $$PendingOperationsTableUpdateCompanionBuilder,
      (PendingOperation, $$PendingOperationsTableReferences),
      PendingOperation,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$RunSessionsTableCreateCompanionBuilder =
    RunSessionsCompanion Function({
      required String id,
      required String performedOn,
      required String source,
      required String status,
      required int elapsedMs,
      Value<int?> timerStartedAtMs,
      required int distanceMm,
      required int createdAtMs,
      required int checkpointAtMs,
      Value<int?> deletedAtMs,
      Value<int> rowid,
    });
typedef $$RunSessionsTableUpdateCompanionBuilder =
    RunSessionsCompanion Function({
      Value<String> id,
      Value<String> performedOn,
      Value<String> source,
      Value<String> status,
      Value<int> elapsedMs,
      Value<int?> timerStartedAtMs,
      Value<int> distanceMm,
      Value<int> createdAtMs,
      Value<int> checkpointAtMs,
      Value<int?> deletedAtMs,
      Value<int> rowid,
    });

final class $$RunSessionsTableReferences
    extends BaseReferences<_$AppDatabase, $RunSessionsTable, RunSession> {
  $$RunSessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RunPointsTable, List<RunPoint>>
  _runPointsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.runPoints,
    aliasName: 'run_sessions__id__run_points__run_id',
  );

  $$RunPointsTableProcessedTableManager get runPointsRefs {
    final manager = $$RunPointsTableTableManager(
      $_db,
      $_db.runPoints,
    ).filter((f) => f.runId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_runPointsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RunSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $RunSessionsTable> {
  $$RunSessionsTableFilterComposer({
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

  ColumnFilters<String> get performedOn => $composableBuilder(
    column: $table.performedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elapsedMs => $composableBuilder(
    column: $table.elapsedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timerStartedAtMs => $composableBuilder(
    column: $table.timerStartedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get distanceMm => $composableBuilder(
    column: $table.distanceMm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get checkpointAtMs => $composableBuilder(
    column: $table.checkpointAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> runPointsRefs(
    Expression<bool> Function($$RunPointsTableFilterComposer f) f,
  ) {
    final $$RunPointsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.runPoints,
      getReferencedColumn: (t) => t.runId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RunPointsTableFilterComposer(
            $db: $db,
            $table: $db.runPoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RunSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $RunSessionsTable> {
  $$RunSessionsTableOrderingComposer({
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

  ColumnOrderings<String> get performedOn => $composableBuilder(
    column: $table.performedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elapsedMs => $composableBuilder(
    column: $table.elapsedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timerStartedAtMs => $composableBuilder(
    column: $table.timerStartedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get distanceMm => $composableBuilder(
    column: $table.distanceMm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get checkpointAtMs => $composableBuilder(
    column: $table.checkpointAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RunSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RunSessionsTable> {
  $$RunSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get performedOn => $composableBuilder(
    column: $table.performedOn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get elapsedMs =>
      $composableBuilder(column: $table.elapsedMs, builder: (column) => column);

  GeneratedColumn<int> get timerStartedAtMs => $composableBuilder(
    column: $table.timerStartedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get distanceMm => $composableBuilder(
    column: $table.distanceMm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get checkpointAtMs => $composableBuilder(
    column: $table.checkpointAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  Expression<T> runPointsRefs<T extends Object>(
    Expression<T> Function($$RunPointsTableAnnotationComposer a) f,
  ) {
    final $$RunPointsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.runPoints,
      getReferencedColumn: (t) => t.runId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RunPointsTableAnnotationComposer(
            $db: $db,
            $table: $db.runPoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RunSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RunSessionsTable,
          RunSession,
          $$RunSessionsTableFilterComposer,
          $$RunSessionsTableOrderingComposer,
          $$RunSessionsTableAnnotationComposer,
          $$RunSessionsTableCreateCompanionBuilder,
          $$RunSessionsTableUpdateCompanionBuilder,
          (RunSession, $$RunSessionsTableReferences),
          RunSession,
          PrefetchHooks Function({bool runPointsRefs})
        > {
  $$RunSessionsTableTableManager(_$AppDatabase db, $RunSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RunSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RunSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RunSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> performedOn = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> elapsedMs = const Value.absent(),
                Value<int?> timerStartedAtMs = const Value.absent(),
                Value<int> distanceMm = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> checkpointAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RunSessionsCompanion(
                id: id,
                performedOn: performedOn,
                source: source,
                status: status,
                elapsedMs: elapsedMs,
                timerStartedAtMs: timerStartedAtMs,
                distanceMm: distanceMm,
                createdAtMs: createdAtMs,
                checkpointAtMs: checkpointAtMs,
                deletedAtMs: deletedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String performedOn,
                required String source,
                required String status,
                required int elapsedMs,
                Value<int?> timerStartedAtMs = const Value.absent(),
                required int distanceMm,
                required int createdAtMs,
                required int checkpointAtMs,
                Value<int?> deletedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RunSessionsCompanion.insert(
                id: id,
                performedOn: performedOn,
                source: source,
                status: status,
                elapsedMs: elapsedMs,
                timerStartedAtMs: timerStartedAtMs,
                distanceMm: distanceMm,
                createdAtMs: createdAtMs,
                checkpointAtMs: checkpointAtMs,
                deletedAtMs: deletedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RunSessionsTable, RunSession>(table),
                  $$RunSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({runPointsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (runPointsRefs) db.runPoints],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (runPointsRefs)
                    await $_getPrefetchedData<
                      RunSession,
                      $RunSessionsTable,
                      RunPoint
                    >(
                      currentTable: table,
                      referencedTable: $$RunSessionsTableReferences
                          ._runPointsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$RunSessionsTableReferences(
                            db,
                            table,
                            p0,
                          ).runPointsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.runId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$RunSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RunSessionsTable,
      RunSession,
      $$RunSessionsTableFilterComposer,
      $$RunSessionsTableOrderingComposer,
      $$RunSessionsTableAnnotationComposer,
      $$RunSessionsTableCreateCompanionBuilder,
      $$RunSessionsTableUpdateCompanionBuilder,
      (RunSession, $$RunSessionsTableReferences),
      RunSession,
      PrefetchHooks Function({bool runPointsRefs})
    >;
typedef $$RunPointsTableCreateCompanionBuilder = RunPointsCompanion Function({
  required String id,
  required String runId,
  required double latitude,
  required double longitude,
  required double accuracy,
  required int measuredAtMs,
  required int deltaMm,
  Value<int> rowid,
});
typedef $$RunPointsTableUpdateCompanionBuilder = RunPointsCompanion Function({
  Value<String> id,
  Value<String> runId,
  Value<double> latitude,
  Value<double> longitude,
  Value<double> accuracy,
  Value<int> measuredAtMs,
  Value<int> deltaMm,
  Value<int> rowid,
});

final class $$RunPointsTableReferences
    extends BaseReferences<_$AppDatabase, $RunPointsTable, RunPoint> {
  $$RunPointsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RunSessionsTable _runIdTable(_$AppDatabase db) =>
      db.runSessions.createAlias('run_points__run_id__run_sessions__id');

  $$RunSessionsTableProcessedTableManager get runId {
    final $_column = $_itemColumn<String>('run_id')!;

    final manager = $$RunSessionsTableTableManager(
      $_db,
      $_db.runSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_runIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RunPointsTableFilterComposer
    extends Composer<_$AppDatabase, $RunPointsTable> {
  $$RunPointsTableFilterComposer({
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

  ColumnFilters<int> get measuredAtMs => $composableBuilder(
    column: $table.measuredAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deltaMm => $composableBuilder(
    column: $table.deltaMm,
    builder: (column) => ColumnFilters(column),
  );

  $$RunSessionsTableFilterComposer get runId {
    final $$RunSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.runId,
      referencedTable: $db.runSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RunSessionsTableFilterComposer(
            $db: $db,
            $table: $db.runSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RunPointsTableOrderingComposer
    extends Composer<_$AppDatabase, $RunPointsTable> {
  $$RunPointsTableOrderingComposer({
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

  ColumnOrderings<int> get measuredAtMs => $composableBuilder(
    column: $table.measuredAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deltaMm => $composableBuilder(
    column: $table.deltaMm,
    builder: (column) => ColumnOrderings(column),
  );

  $$RunSessionsTableOrderingComposer get runId {
    final $$RunSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.runId,
      referencedTable: $db.runSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RunSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.runSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RunPointsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RunPointsTable> {
  $$RunPointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get accuracy =>
      $composableBuilder(column: $table.accuracy, builder: (column) => column);

  GeneratedColumn<int> get measuredAtMs => $composableBuilder(
    column: $table.measuredAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deltaMm =>
      $composableBuilder(column: $table.deltaMm, builder: (column) => column);

  $$RunSessionsTableAnnotationComposer get runId {
    final $$RunSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.runId,
      referencedTable: $db.runSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RunSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.runSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RunPointsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RunPointsTable,
          RunPoint,
          $$RunPointsTableFilterComposer,
          $$RunPointsTableOrderingComposer,
          $$RunPointsTableAnnotationComposer,
          $$RunPointsTableCreateCompanionBuilder,
          $$RunPointsTableUpdateCompanionBuilder,
          (RunPoint, $$RunPointsTableReferences),
          RunPoint,
          PrefetchHooks Function({bool runId})
        > {
  $$RunPointsTableTableManager(_$AppDatabase db, $RunPointsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RunPointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RunPointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RunPointsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> runId = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<double> accuracy = const Value.absent(),
                Value<int> measuredAtMs = const Value.absent(),
                Value<int> deltaMm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RunPointsCompanion(
                id: id,
                runId: runId,
                latitude: latitude,
                longitude: longitude,
                accuracy: accuracy,
                measuredAtMs: measuredAtMs,
                deltaMm: deltaMm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String runId,
                required double latitude,
                required double longitude,
                required double accuracy,
                required int measuredAtMs,
                required int deltaMm,
                Value<int> rowid = const Value.absent(),
              }) => RunPointsCompanion.insert(
                id: id,
                runId: runId,
                latitude: latitude,
                longitude: longitude,
                accuracy: accuracy,
                measuredAtMs: measuredAtMs,
                deltaMm: deltaMm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RunPointsTable, RunPoint>(table),
                  $$RunPointsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({runId = false}) {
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
                    if (runId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.runId,
                        referencedTable: $$RunPointsTableReferences._runIdTable(
                          db,
                        ),
                        referencedColumn: $$RunPointsTableReferences
                            ._runIdTable(db)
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

typedef $$RunPointsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RunPointsTable,
      RunPoint,
      $$RunPointsTableFilterComposer,
      $$RunPointsTableOrderingComposer,
      $$RunPointsTableAnnotationComposer,
      $$RunPointsTableCreateCompanionBuilder,
      $$RunPointsTableUpdateCompanionBuilder,
      (RunPoint, $$RunPointsTableReferences),
      RunPoint,
      PrefetchHooks Function({bool runId})
    >;
typedef $$MealMenusTableCreateCompanionBuilder = MealMenusCompanion Function({
  required String id,
  required String name,
  required String description,
  required int kcal,
  required String mealType,
  required int updatedAtMs,
  Value<String> componentsJson,
  Value<int> rowid,
});
typedef $$MealMenusTableUpdateCompanionBuilder = MealMenusCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> description,
  Value<int> kcal,
  Value<String> mealType,
  Value<int> updatedAtMs,
  Value<String> componentsJson,
  Value<int> rowid,
});

class $$MealMenusTableFilterComposer
    extends Composer<_$AppDatabase, $MealMenusTable> {
  $$MealMenusTableFilterComposer({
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

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mealType => $composableBuilder(
    column: $table.mealType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get componentsJson => $composableBuilder(
    column: $table.componentsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MealMenusTableOrderingComposer
    extends Composer<_$AppDatabase, $MealMenusTable> {
  $$MealMenusTableOrderingComposer({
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

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mealType => $composableBuilder(
    column: $table.mealType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get componentsJson => $composableBuilder(
    column: $table.componentsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MealMenusTableAnnotationComposer
    extends Composer<_$AppDatabase, $MealMenusTable> {
  $$MealMenusTableAnnotationComposer({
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

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get kcal =>
      $composableBuilder(column: $table.kcal, builder: (column) => column);

  GeneratedColumn<String> get mealType =>
      $composableBuilder(column: $table.mealType, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get componentsJson => $composableBuilder(
    column: $table.componentsJson,
    builder: (column) => column,
  );
}

class $$MealMenusTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MealMenusTable,
          MealMenu,
          $$MealMenusTableFilterComposer,
          $$MealMenusTableOrderingComposer,
          $$MealMenusTableAnnotationComposer,
          $$MealMenusTableCreateCompanionBuilder,
          $$MealMenusTableUpdateCompanionBuilder,
          (MealMenu, BaseReferences<_$AppDatabase, $MealMenusTable, MealMenu>),
          MealMenu,
          PrefetchHooks Function()
        > {
  $$MealMenusTableTableManager(_$AppDatabase db, $MealMenusTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MealMenusTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MealMenusTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MealMenusTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> kcal = const Value.absent(),
                Value<String> mealType = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<String> componentsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealMenusCompanion(
                id: id,
                name: name,
                description: description,
                kcal: kcal,
                mealType: mealType,
                updatedAtMs: updatedAtMs,
                componentsJson: componentsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String description,
                required int kcal,
                required String mealType,
                required int updatedAtMs,
                Value<String> componentsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealMenusCompanion.insert(
                id: id,
                name: name,
                description: description,
                kcal: kcal,
                mealType: mealType,
                updatedAtMs: updatedAtMs,
                componentsJson: componentsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MealMenusTable, MealMenu>(table),
                  BaseReferences<_$AppDatabase, $MealMenusTable, MealMenu>(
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

typedef $$MealMenusTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MealMenusTable,
      MealMenu,
      $$MealMenusTableFilterComposer,
      $$MealMenusTableOrderingComposer,
      $$MealMenusTableAnnotationComposer,
      $$MealMenusTableCreateCompanionBuilder,
      $$MealMenusTableUpdateCompanionBuilder,
      (MealMenu, BaseReferences<_$AppDatabase, $MealMenusTable, MealMenu>),
      MealMenu,
      PrefetchHooks Function()
    >;
typedef $$MealEntriesTableCreateCompanionBuilder =
    MealEntriesCompanion Function({
      required String id,
      required String performedOn,
      required String name,
      required String description,
      required int kcal,
      required String mealType,
      required String status,
      Value<String?> menuId,
      required int createdAtMs,
      Value<int?> minuteOfDay,
      Value<String> componentsJson,
      Value<int> rowid,
    });
typedef $$MealEntriesTableUpdateCompanionBuilder =
    MealEntriesCompanion Function({
      Value<String> id,
      Value<String> performedOn,
      Value<String> name,
      Value<String> description,
      Value<int> kcal,
      Value<String> mealType,
      Value<String> status,
      Value<String?> menuId,
      Value<int> createdAtMs,
      Value<int?> minuteOfDay,
      Value<String> componentsJson,
      Value<int> rowid,
    });

class $$MealEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $MealEntriesTable> {
  $$MealEntriesTableFilterComposer({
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

  ColumnFilters<String> get performedOn => $composableBuilder(
    column: $table.performedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mealType => $composableBuilder(
    column: $table.mealType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get menuId => $composableBuilder(
    column: $table.menuId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get componentsJson => $composableBuilder(
    column: $table.componentsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MealEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $MealEntriesTable> {
  $$MealEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get performedOn => $composableBuilder(
    column: $table.performedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mealType => $composableBuilder(
    column: $table.mealType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get menuId => $composableBuilder(
    column: $table.menuId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get componentsJson => $composableBuilder(
    column: $table.componentsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MealEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MealEntriesTable> {
  $$MealEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get performedOn => $composableBuilder(
    column: $table.performedOn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get kcal =>
      $composableBuilder(column: $table.kcal, builder: (column) => column);

  GeneratedColumn<String> get mealType =>
      $composableBuilder(column: $table.mealType, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get menuId =>
      $composableBuilder(column: $table.menuId, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get componentsJson => $composableBuilder(
    column: $table.componentsJson,
    builder: (column) => column,
  );
}

class $$MealEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MealEntriesTable,
          MealEntry,
          $$MealEntriesTableFilterComposer,
          $$MealEntriesTableOrderingComposer,
          $$MealEntriesTableAnnotationComposer,
          $$MealEntriesTableCreateCompanionBuilder,
          $$MealEntriesTableUpdateCompanionBuilder,
          (
            MealEntry,
            BaseReferences<_$AppDatabase, $MealEntriesTable, MealEntry>,
          ),
          MealEntry,
          PrefetchHooks Function()
        > {
  $$MealEntriesTableTableManager(_$AppDatabase db, $MealEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MealEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MealEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MealEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> performedOn = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> kcal = const Value.absent(),
                Value<String> mealType = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> menuId = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int?> minuteOfDay = const Value.absent(),
                Value<String> componentsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealEntriesCompanion(
                id: id,
                performedOn: performedOn,
                name: name,
                description: description,
                kcal: kcal,
                mealType: mealType,
                status: status,
                menuId: menuId,
                createdAtMs: createdAtMs,
                minuteOfDay: minuteOfDay,
                componentsJson: componentsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String performedOn,
                required String name,
                required String description,
                required int kcal,
                required String mealType,
                required String status,
                Value<String?> menuId = const Value.absent(),
                required int createdAtMs,
                Value<int?> minuteOfDay = const Value.absent(),
                Value<String> componentsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealEntriesCompanion.insert(
                id: id,
                performedOn: performedOn,
                name: name,
                description: description,
                kcal: kcal,
                mealType: mealType,
                status: status,
                menuId: menuId,
                createdAtMs: createdAtMs,
                minuteOfDay: minuteOfDay,
                componentsJson: componentsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MealEntriesTable, MealEntry>(table),
                  BaseReferences<_$AppDatabase, $MealEntriesTable, MealEntry>(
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

typedef $$MealEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MealEntriesTable,
      MealEntry,
      $$MealEntriesTableFilterComposer,
      $$MealEntriesTableOrderingComposer,
      $$MealEntriesTableAnnotationComposer,
      $$MealEntriesTableCreateCompanionBuilder,
      $$MealEntriesTableUpdateCompanionBuilder,
      (MealEntry, BaseReferences<_$AppDatabase, $MealEntriesTable, MealEntry>),
      MealEntry,
      PrefetchHooks Function()
    >;
typedef $$HeartSamplesTableCreateCompanionBuilder =
    HeartSamplesCompanion Function({
      required String id,
      required String deviceId,
      required int bpmMilli,
      required int measuredAtMs,
      required bool simulated,
      required String payloadSha256,
      Value<int> rowid,
    });
typedef $$HeartSamplesTableUpdateCompanionBuilder =
    HeartSamplesCompanion Function({
      Value<String> id,
      Value<String> deviceId,
      Value<int> bpmMilli,
      Value<int> measuredAtMs,
      Value<bool> simulated,
      Value<String> payloadSha256,
      Value<int> rowid,
    });

class $$HeartSamplesTableFilterComposer
    extends Composer<_$AppDatabase, $HeartSamplesTable> {
  $$HeartSamplesTableFilterComposer({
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

  ColumnFilters<int> get bpmMilli => $composableBuilder(
    column: $table.bpmMilli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get measuredAtMs => $composableBuilder(
    column: $table.measuredAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get simulated => $composableBuilder(
    column: $table.simulated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadSha256 => $composableBuilder(
    column: $table.payloadSha256,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HeartSamplesTableOrderingComposer
    extends Composer<_$AppDatabase, $HeartSamplesTable> {
  $$HeartSamplesTableOrderingComposer({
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

  ColumnOrderings<int> get bpmMilli => $composableBuilder(
    column: $table.bpmMilli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get measuredAtMs => $composableBuilder(
    column: $table.measuredAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get simulated => $composableBuilder(
    column: $table.simulated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadSha256 => $composableBuilder(
    column: $table.payloadSha256,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HeartSamplesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HeartSamplesTable> {
  $$HeartSamplesTableAnnotationComposer({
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

  GeneratedColumn<int> get bpmMilli =>
      $composableBuilder(column: $table.bpmMilli, builder: (column) => column);

  GeneratedColumn<int> get measuredAtMs => $composableBuilder(
    column: $table.measuredAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get simulated =>
      $composableBuilder(column: $table.simulated, builder: (column) => column);

  GeneratedColumn<String> get payloadSha256 => $composableBuilder(
    column: $table.payloadSha256,
    builder: (column) => column,
  );
}

class $$HeartSamplesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HeartSamplesTable,
          HeartSample,
          $$HeartSamplesTableFilterComposer,
          $$HeartSamplesTableOrderingComposer,
          $$HeartSamplesTableAnnotationComposer,
          $$HeartSamplesTableCreateCompanionBuilder,
          $$HeartSamplesTableUpdateCompanionBuilder,
          (
            HeartSample,
            BaseReferences<_$AppDatabase, $HeartSamplesTable, HeartSample>,
          ),
          HeartSample,
          PrefetchHooks Function()
        > {
  $$HeartSamplesTableTableManager(_$AppDatabase db, $HeartSamplesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HeartSamplesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HeartSamplesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HeartSamplesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> bpmMilli = const Value.absent(),
                Value<int> measuredAtMs = const Value.absent(),
                Value<bool> simulated = const Value.absent(),
                Value<String> payloadSha256 = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HeartSamplesCompanion(
                id: id,
                deviceId: deviceId,
                bpmMilli: bpmMilli,
                measuredAtMs: measuredAtMs,
                simulated: simulated,
                payloadSha256: payloadSha256,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String deviceId,
                required int bpmMilli,
                required int measuredAtMs,
                required bool simulated,
                required String payloadSha256,
                Value<int> rowid = const Value.absent(),
              }) => HeartSamplesCompanion.insert(
                id: id,
                deviceId: deviceId,
                bpmMilli: bpmMilli,
                measuredAtMs: measuredAtMs,
                simulated: simulated,
                payloadSha256: payloadSha256,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HeartSamplesTable, HeartSample>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HeartSamplesTable,
                    HeartSample
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HeartSamplesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HeartSamplesTable,
      HeartSample,
      $$HeartSamplesTableFilterComposer,
      $$HeartSamplesTableOrderingComposer,
      $$HeartSamplesTableAnnotationComposer,
      $$HeartSamplesTableCreateCompanionBuilder,
      $$HeartSamplesTableUpdateCompanionBuilder,
      (
        HeartSample,
        BaseReferences<_$AppDatabase, $HeartSamplesTable, HeartSample>,
      ),
      HeartSample,
      PrefetchHooks Function()
    >;
typedef $$HealthRecordsTableCreateCompanionBuilder =
    HealthRecordsCompanion Function({
      required String id,
      required String kind,
      required String sourcePackage,
      required String externalId,
      required int startAtMs,
      required int endAtMs,
      required int offsetMinutes,
      required int sourceModifiedAtMs,
      required String payloadJson,
      required String payloadSha256,
      required int importedAtMs,
      Value<int?> metricValue,
      Value<int> sampleCount,
      Value<int> rowid,
    });
typedef $$HealthRecordsTableUpdateCompanionBuilder =
    HealthRecordsCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<String> sourcePackage,
      Value<String> externalId,
      Value<int> startAtMs,
      Value<int> endAtMs,
      Value<int> offsetMinutes,
      Value<int> sourceModifiedAtMs,
      Value<String> payloadJson,
      Value<String> payloadSha256,
      Value<int> importedAtMs,
      Value<int?> metricValue,
      Value<int> sampleCount,
      Value<int> rowid,
    });

final class $$HealthRecordsTableReferences
    extends BaseReferences<_$AppDatabase, $HealthRecordsTable, HealthRecord> {
  $$HealthRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$HealthHeartSamplesTable, List<HealthHeartSample>>
  _healthHeartSamplesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.healthHeartSamples,
        aliasName: 'health_records__id__health_heart_samples__record_id',
      );

  $$HealthHeartSamplesTableProcessedTableManager get healthHeartSamplesRefs {
    final manager = $$HealthHeartSamplesTableTableManager(
      $_db,
      $_db.healthHeartSamples,
    ).filter((f) => f.recordId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _healthHeartSamplesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$HealthRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $HealthRecordsTable> {
  $$HealthRecordsTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourcePackage => $composableBuilder(
    column: $table.sourcePackage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startAtMs => $composableBuilder(
    column: $table.startAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endAtMs => $composableBuilder(
    column: $table.endAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get offsetMinutes => $composableBuilder(
    column: $table.offsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourceModifiedAtMs => $composableBuilder(
    column: $table.sourceModifiedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadSha256 => $composableBuilder(
    column: $table.payloadSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get importedAtMs => $composableBuilder(
    column: $table.importedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get metricValue => $composableBuilder(
    column: $table.metricValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sampleCount => $composableBuilder(
    column: $table.sampleCount,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> healthHeartSamplesRefs(
    Expression<bool> Function($$HealthHeartSamplesTableFilterComposer f) f,
  ) {
    final $$HealthHeartSamplesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.healthHeartSamples,
      getReferencedColumn: (t) => t.recordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HealthHeartSamplesTableFilterComposer(
            $db: $db,
            $table: $db.healthHeartSamples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$HealthRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $HealthRecordsTable> {
  $$HealthRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourcePackage => $composableBuilder(
    column: $table.sourcePackage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startAtMs => $composableBuilder(
    column: $table.startAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endAtMs => $composableBuilder(
    column: $table.endAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get offsetMinutes => $composableBuilder(
    column: $table.offsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourceModifiedAtMs => $composableBuilder(
    column: $table.sourceModifiedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadSha256 => $composableBuilder(
    column: $table.payloadSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get importedAtMs => $composableBuilder(
    column: $table.importedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get metricValue => $composableBuilder(
    column: $table.metricValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sampleCount => $composableBuilder(
    column: $table.sampleCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HealthRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HealthRecordsTable> {
  $$HealthRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get sourcePackage => $composableBuilder(
    column: $table.sourcePackage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startAtMs =>
      $composableBuilder(column: $table.startAtMs, builder: (column) => column);

  GeneratedColumn<int> get endAtMs =>
      $composableBuilder(column: $table.endAtMs, builder: (column) => column);

  GeneratedColumn<int> get offsetMinutes => $composableBuilder(
    column: $table.offsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sourceModifiedAtMs => $composableBuilder(
    column: $table.sourceModifiedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadSha256 => $composableBuilder(
    column: $table.payloadSha256,
    builder: (column) => column,
  );

  GeneratedColumn<int> get importedAtMs => $composableBuilder(
    column: $table.importedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get metricValue => $composableBuilder(
    column: $table.metricValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sampleCount => $composableBuilder(
    column: $table.sampleCount,
    builder: (column) => column,
  );

  Expression<T> healthHeartSamplesRefs<T extends Object>(
    Expression<T> Function($$HealthHeartSamplesTableAnnotationComposer a) f,
  ) {
    final $$HealthHeartSamplesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.healthHeartSamples,
          getReferencedColumn: (t) => t.recordId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$HealthHeartSamplesTableAnnotationComposer(
                $db: $db,
                $table: $db.healthHeartSamples,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$HealthRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HealthRecordsTable,
          HealthRecord,
          $$HealthRecordsTableFilterComposer,
          $$HealthRecordsTableOrderingComposer,
          $$HealthRecordsTableAnnotationComposer,
          $$HealthRecordsTableCreateCompanionBuilder,
          $$HealthRecordsTableUpdateCompanionBuilder,
          (HealthRecord, $$HealthRecordsTableReferences),
          HealthRecord,
          PrefetchHooks Function({bool healthHeartSamplesRefs})
        > {
  $$HealthRecordsTableTableManager(_$AppDatabase db, $HealthRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HealthRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HealthRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HealthRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> sourcePackage = const Value.absent(),
                Value<String> externalId = const Value.absent(),
                Value<int> startAtMs = const Value.absent(),
                Value<int> endAtMs = const Value.absent(),
                Value<int> offsetMinutes = const Value.absent(),
                Value<int> sourceModifiedAtMs = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String> payloadSha256 = const Value.absent(),
                Value<int> importedAtMs = const Value.absent(),
                Value<int?> metricValue = const Value.absent(),
                Value<int> sampleCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthRecordsCompanion(
                id: id,
                kind: kind,
                sourcePackage: sourcePackage,
                externalId: externalId,
                startAtMs: startAtMs,
                endAtMs: endAtMs,
                offsetMinutes: offsetMinutes,
                sourceModifiedAtMs: sourceModifiedAtMs,
                payloadJson: payloadJson,
                payloadSha256: payloadSha256,
                importedAtMs: importedAtMs,
                metricValue: metricValue,
                sampleCount: sampleCount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required String sourcePackage,
                required String externalId,
                required int startAtMs,
                required int endAtMs,
                required int offsetMinutes,
                required int sourceModifiedAtMs,
                required String payloadJson,
                required String payloadSha256,
                required int importedAtMs,
                Value<int?> metricValue = const Value.absent(),
                Value<int> sampleCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthRecordsCompanion.insert(
                id: id,
                kind: kind,
                sourcePackage: sourcePackage,
                externalId: externalId,
                startAtMs: startAtMs,
                endAtMs: endAtMs,
                offsetMinutes: offsetMinutes,
                sourceModifiedAtMs: sourceModifiedAtMs,
                payloadJson: payloadJson,
                payloadSha256: payloadSha256,
                importedAtMs: importedAtMs,
                metricValue: metricValue,
                sampleCount: sampleCount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HealthRecordsTable, HealthRecord>(table),
                  $$HealthRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({healthHeartSamplesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (healthHeartSamplesRefs) db.healthHeartSamples,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (healthHeartSamplesRefs)
                    await $_getPrefetchedData<
                      HealthRecord,
                      $HealthRecordsTable,
                      HealthHeartSample
                    >(
                      currentTable: table,
                      referencedTable: $$HealthRecordsTableReferences
                          ._healthHeartSamplesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$HealthRecordsTableReferences(
                            db,
                            table,
                            p0,
                          ).healthHeartSamplesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.recordId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$HealthRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HealthRecordsTable,
      HealthRecord,
      $$HealthRecordsTableFilterComposer,
      $$HealthRecordsTableOrderingComposer,
      $$HealthRecordsTableAnnotationComposer,
      $$HealthRecordsTableCreateCompanionBuilder,
      $$HealthRecordsTableUpdateCompanionBuilder,
      (HealthRecord, $$HealthRecordsTableReferences),
      HealthRecord,
      PrefetchHooks Function({bool healthHeartSamplesRefs})
    >;
typedef $$HealthImportJobsTableCreateCompanionBuilder =
    HealthImportJobsCompanion Function({
      required String id,
      required String state,
      required int startedAtMs,
      Value<int?> finishedAtMs,
      required String requestJson,
      Value<String?> summaryJson,
      Value<int> rowid,
    });
typedef $$HealthImportJobsTableUpdateCompanionBuilder =
    HealthImportJobsCompanion Function({
      Value<String> id,
      Value<String> state,
      Value<int> startedAtMs,
      Value<int?> finishedAtMs,
      Value<String> requestJson,
      Value<String?> summaryJson,
      Value<int> rowid,
    });

final class $$HealthImportJobsTableReferences
    extends
        BaseReferences<_$AppDatabase, $HealthImportJobsTable, HealthImportJob> {
  $$HealthImportJobsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $HealthImportStagingTable,
    List<HealthImportStagingData>
  >
  _healthImportStagingRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.healthImportStaging,
        aliasName: 'health_import_jobs__id__health_import_staging__job_id',
      );

  $$HealthImportStagingTableProcessedTableManager get healthImportStagingRefs {
    final manager = $$HealthImportStagingTableTableManager(
      $_db,
      $_db.healthImportStaging,
    ).filter((f) => f.jobId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _healthImportStagingRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$HealthImportJobsTableFilterComposer
    extends Composer<_$AppDatabase, $HealthImportJobsTable> {
  $$HealthImportJobsTableFilterComposer({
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

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get finishedAtMs => $composableBuilder(
    column: $table.finishedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get requestJson => $composableBuilder(
    column: $table.requestJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summaryJson => $composableBuilder(
    column: $table.summaryJson,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> healthImportStagingRefs(
    Expression<bool> Function($$HealthImportStagingTableFilterComposer f) f,
  ) {
    final $$HealthImportStagingTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.healthImportStaging,
      getReferencedColumn: (t) => t.jobId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HealthImportStagingTableFilterComposer(
            $db: $db,
            $table: $db.healthImportStaging,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$HealthImportJobsTableOrderingComposer
    extends Composer<_$AppDatabase, $HealthImportJobsTable> {
  $$HealthImportJobsTableOrderingComposer({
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

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get finishedAtMs => $composableBuilder(
    column: $table.finishedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get requestJson => $composableBuilder(
    column: $table.requestJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summaryJson => $composableBuilder(
    column: $table.summaryJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HealthImportJobsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HealthImportJobsTable> {
  $$HealthImportJobsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get finishedAtMs => $composableBuilder(
    column: $table.finishedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get requestJson => $composableBuilder(
    column: $table.requestJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get summaryJson => $composableBuilder(
    column: $table.summaryJson,
    builder: (column) => column,
  );

  Expression<T> healthImportStagingRefs<T extends Object>(
    Expression<T> Function($$HealthImportStagingTableAnnotationComposer a) f,
  ) {
    final $$HealthImportStagingTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.healthImportStaging,
          getReferencedColumn: (t) => t.jobId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$HealthImportStagingTableAnnotationComposer(
                $db: $db,
                $table: $db.healthImportStaging,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$HealthImportJobsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HealthImportJobsTable,
          HealthImportJob,
          $$HealthImportJobsTableFilterComposer,
          $$HealthImportJobsTableOrderingComposer,
          $$HealthImportJobsTableAnnotationComposer,
          $$HealthImportJobsTableCreateCompanionBuilder,
          $$HealthImportJobsTableUpdateCompanionBuilder,
          (HealthImportJob, $$HealthImportJobsTableReferences),
          HealthImportJob,
          PrefetchHooks Function({bool healthImportStagingRefs})
        > {
  $$HealthImportJobsTableTableManager(
    _$AppDatabase db,
    $HealthImportJobsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HealthImportJobsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HealthImportJobsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HealthImportJobsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int> startedAtMs = const Value.absent(),
                Value<int?> finishedAtMs = const Value.absent(),
                Value<String> requestJson = const Value.absent(),
                Value<String?> summaryJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthImportJobsCompanion(
                id: id,
                state: state,
                startedAtMs: startedAtMs,
                finishedAtMs: finishedAtMs,
                requestJson: requestJson,
                summaryJson: summaryJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String state,
                required int startedAtMs,
                Value<int?> finishedAtMs = const Value.absent(),
                required String requestJson,
                Value<String?> summaryJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthImportJobsCompanion.insert(
                id: id,
                state: state,
                startedAtMs: startedAtMs,
                finishedAtMs: finishedAtMs,
                requestJson: requestJson,
                summaryJson: summaryJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HealthImportJobsTable, HealthImportJob>(table),
                  $$HealthImportJobsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({healthImportStagingRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (healthImportStagingRefs) db.healthImportStaging,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (healthImportStagingRefs)
                    await $_getPrefetchedData<
                      HealthImportJob,
                      $HealthImportJobsTable,
                      HealthImportStagingData
                    >(
                      currentTable: table,
                      referencedTable: $$HealthImportJobsTableReferences
                          ._healthImportStagingRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$HealthImportJobsTableReferences(
                            db,
                            table,
                            p0,
                          ).healthImportStagingRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.jobId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$HealthImportJobsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HealthImportJobsTable,
      HealthImportJob,
      $$HealthImportJobsTableFilterComposer,
      $$HealthImportJobsTableOrderingComposer,
      $$HealthImportJobsTableAnnotationComposer,
      $$HealthImportJobsTableCreateCompanionBuilder,
      $$HealthImportJobsTableUpdateCompanionBuilder,
      (HealthImportJob, $$HealthImportJobsTableReferences),
      HealthImportJob,
      PrefetchHooks Function({bool healthImportStagingRefs})
    >;
typedef $$HealthImportStagingTableCreateCompanionBuilder =
    HealthImportStagingCompanion Function({
      required String jobId,
      required String recordId,
      required String envelopeJson,
      Value<int> rowid,
    });
typedef $$HealthImportStagingTableUpdateCompanionBuilder =
    HealthImportStagingCompanion Function({
      Value<String> jobId,
      Value<String> recordId,
      Value<String> envelopeJson,
      Value<int> rowid,
    });

final class $$HealthImportStagingTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $HealthImportStagingTable,
          HealthImportStagingData
        > {
  $$HealthImportStagingTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $HealthImportJobsTable _jobIdTable(_$AppDatabase db) => db
      .healthImportJobs
      .createAlias('health_import_staging__job_id__health_import_jobs__id');

  $$HealthImportJobsTableProcessedTableManager get jobId {
    final $_column = $_itemColumn<String>('job_id')!;

    final manager = $$HealthImportJobsTableTableManager(
      $_db,
      $_db.healthImportJobs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_jobIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HealthImportStagingTableFilterComposer
    extends Composer<_$AppDatabase, $HealthImportStagingTable> {
  $$HealthImportStagingTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get envelopeJson => $composableBuilder(
    column: $table.envelopeJson,
    builder: (column) => ColumnFilters(column),
  );

  $$HealthImportJobsTableFilterComposer get jobId {
    final $$HealthImportJobsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.healthImportJobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HealthImportJobsTableFilterComposer(
            $db: $db,
            $table: $db.healthImportJobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HealthImportStagingTableOrderingComposer
    extends Composer<_$AppDatabase, $HealthImportStagingTable> {
  $$HealthImportStagingTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get envelopeJson => $composableBuilder(
    column: $table.envelopeJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$HealthImportJobsTableOrderingComposer get jobId {
    final $$HealthImportJobsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.healthImportJobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HealthImportJobsTableOrderingComposer(
            $db: $db,
            $table: $db.healthImportJobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HealthImportStagingTableAnnotationComposer
    extends Composer<_$AppDatabase, $HealthImportStagingTable> {
  $$HealthImportStagingTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => column);

  GeneratedColumn<String> get envelopeJson => $composableBuilder(
    column: $table.envelopeJson,
    builder: (column) => column,
  );

  $$HealthImportJobsTableAnnotationComposer get jobId {
    final $$HealthImportJobsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.healthImportJobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HealthImportJobsTableAnnotationComposer(
            $db: $db,
            $table: $db.healthImportJobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HealthImportStagingTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HealthImportStagingTable,
          HealthImportStagingData,
          $$HealthImportStagingTableFilterComposer,
          $$HealthImportStagingTableOrderingComposer,
          $$HealthImportStagingTableAnnotationComposer,
          $$HealthImportStagingTableCreateCompanionBuilder,
          $$HealthImportStagingTableUpdateCompanionBuilder,
          (HealthImportStagingData, $$HealthImportStagingTableReferences),
          HealthImportStagingData,
          PrefetchHooks Function({bool jobId})
        > {
  $$HealthImportStagingTableTableManager(
    _$AppDatabase db,
    $HealthImportStagingTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HealthImportStagingTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HealthImportStagingTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$HealthImportStagingTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> jobId = const Value.absent(),
                Value<String> recordId = const Value.absent(),
                Value<String> envelopeJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthImportStagingCompanion(
                jobId: jobId,
                recordId: recordId,
                envelopeJson: envelopeJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String jobId,
                required String recordId,
                required String envelopeJson,
                Value<int> rowid = const Value.absent(),
              }) => HealthImportStagingCompanion.insert(
                jobId: jobId,
                recordId: recordId,
                envelopeJson: envelopeJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $HealthImportStagingTable,
                    HealthImportStagingData
                  >(table),
                  $$HealthImportStagingTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({jobId = false}) {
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
                    if (jobId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.jobId,
                        referencedTable: $$HealthImportStagingTableReferences
                            ._jobIdTable(db),
                        referencedColumn: $$HealthImportStagingTableReferences
                            ._jobIdTable(db)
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

typedef $$HealthImportStagingTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HealthImportStagingTable,
      HealthImportStagingData,
      $$HealthImportStagingTableFilterComposer,
      $$HealthImportStagingTableOrderingComposer,
      $$HealthImportStagingTableAnnotationComposer,
      $$HealthImportStagingTableCreateCompanionBuilder,
      $$HealthImportStagingTableUpdateCompanionBuilder,
      (HealthImportStagingData, $$HealthImportStagingTableReferences),
      HealthImportStagingData,
      PrefetchHooks Function({bool jobId})
    >;
typedef $$HealthHeartSamplesTableCreateCompanionBuilder =
    HealthHeartSamplesCompanion Function({
      required String recordId,
      required int position,
      required int measuredAtMs,
      required int bpm,
      Value<int> rowid,
    });
typedef $$HealthHeartSamplesTableUpdateCompanionBuilder =
    HealthHeartSamplesCompanion Function({
      Value<String> recordId,
      Value<int> position,
      Value<int> measuredAtMs,
      Value<int> bpm,
      Value<int> rowid,
    });

final class $$HealthHeartSamplesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $HealthHeartSamplesTable,
          HealthHeartSample
        > {
  $$HealthHeartSamplesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $HealthRecordsTable _recordIdTable(_$AppDatabase db) => db
      .healthRecords
      .createAlias('health_heart_samples__record_id__health_records__id');

  $$HealthRecordsTableProcessedTableManager get recordId {
    final $_column = $_itemColumn<String>('record_id')!;

    final manager = $$HealthRecordsTableTableManager(
      $_db,
      $_db.healthRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HealthHeartSamplesTableFilterComposer
    extends Composer<_$AppDatabase, $HealthHeartSamplesTable> {
  $$HealthHeartSamplesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get measuredAtMs => $composableBuilder(
    column: $table.measuredAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bpm => $composableBuilder(
    column: $table.bpm,
    builder: (column) => ColumnFilters(column),
  );

  $$HealthRecordsTableFilterComposer get recordId {
    final $$HealthRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordId,
      referencedTable: $db.healthRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HealthRecordsTableFilterComposer(
            $db: $db,
            $table: $db.healthRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HealthHeartSamplesTableOrderingComposer
    extends Composer<_$AppDatabase, $HealthHeartSamplesTable> {
  $$HealthHeartSamplesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get measuredAtMs => $composableBuilder(
    column: $table.measuredAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bpm => $composableBuilder(
    column: $table.bpm,
    builder: (column) => ColumnOrderings(column),
  );

  $$HealthRecordsTableOrderingComposer get recordId {
    final $$HealthRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordId,
      referencedTable: $db.healthRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HealthRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.healthRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HealthHeartSamplesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HealthHeartSamplesTable> {
  $$HealthHeartSamplesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get measuredAtMs => $composableBuilder(
    column: $table.measuredAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bpm =>
      $composableBuilder(column: $table.bpm, builder: (column) => column);

  $$HealthRecordsTableAnnotationComposer get recordId {
    final $$HealthRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordId,
      referencedTable: $db.healthRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HealthRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.healthRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HealthHeartSamplesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HealthHeartSamplesTable,
          HealthHeartSample,
          $$HealthHeartSamplesTableFilterComposer,
          $$HealthHeartSamplesTableOrderingComposer,
          $$HealthHeartSamplesTableAnnotationComposer,
          $$HealthHeartSamplesTableCreateCompanionBuilder,
          $$HealthHeartSamplesTableUpdateCompanionBuilder,
          (HealthHeartSample, $$HealthHeartSamplesTableReferences),
          HealthHeartSample,
          PrefetchHooks Function({bool recordId})
        > {
  $$HealthHeartSamplesTableTableManager(
    _$AppDatabase db,
    $HealthHeartSamplesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HealthHeartSamplesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HealthHeartSamplesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HealthHeartSamplesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> recordId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> measuredAtMs = const Value.absent(),
                Value<int> bpm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthHeartSamplesCompanion(
                recordId: recordId,
                position: position,
                measuredAtMs: measuredAtMs,
                bpm: bpm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String recordId,
                required int position,
                required int measuredAtMs,
                required int bpm,
                Value<int> rowid = const Value.absent(),
              }) => HealthHeartSamplesCompanion.insert(
                recordId: recordId,
                position: position,
                measuredAtMs: measuredAtMs,
                bpm: bpm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HealthHeartSamplesTable, HealthHeartSample>(
                    table,
                  ),
                  $$HealthHeartSamplesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recordId = false}) {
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
                    if (recordId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.recordId,
                        referencedTable: $$HealthHeartSamplesTableReferences
                            ._recordIdTable(db),
                        referencedColumn: $$HealthHeartSamplesTableReferences
                            ._recordIdTable(db)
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

typedef $$HealthHeartSamplesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HealthHeartSamplesTable,
      HealthHeartSample,
      $$HealthHeartSamplesTableFilterComposer,
      $$HealthHeartSamplesTableOrderingComposer,
      $$HealthHeartSamplesTableAnnotationComposer,
      $$HealthHeartSamplesTableCreateCompanionBuilder,
      $$HealthHeartSamplesTableUpdateCompanionBuilder,
      (HealthHeartSample, $$HealthHeartSamplesTableReferences),
      HealthHeartSample,
      PrefetchHooks Function({bool recordId})
    >;
typedef $$PersonalPreferencesTableCreateCompanionBuilder =
    PersonalPreferencesCompanion Function({
      required String id,
      Value<int> singleton,
      required String name,
      required String goal,
      Value<int?> heightMm,
      Value<int?> weeklyWorkouts,
      Value<int?> dailyKcal,
      Value<int?> sleepTargetMinutes,
      required String defaultFocus,
      required int statsDays,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int> rowid,
    });
typedef $$PersonalPreferencesTableUpdateCompanionBuilder =
    PersonalPreferencesCompanion Function({
      Value<String> id,
      Value<int> singleton,
      Value<String> name,
      Value<String> goal,
      Value<int?> heightMm,
      Value<int?> weeklyWorkouts,
      Value<int?> dailyKcal,
      Value<int?> sleepTargetMinutes,
      Value<String> defaultFocus,
      Value<int> statsDays,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int> rowid,
    });

class $$PersonalPreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $PersonalPreferencesTable> {
  $$PersonalPreferencesTableFilterComposer({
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

  ColumnFilters<int> get singleton => $composableBuilder(
    column: $table.singleton,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get heightMm => $composableBuilder(
    column: $table.heightMm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weeklyWorkouts => $composableBuilder(
    column: $table.weeklyWorkouts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyKcal => $composableBuilder(
    column: $table.dailyKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sleepTargetMinutes => $composableBuilder(
    column: $table.sleepTargetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultFocus => $composableBuilder(
    column: $table.defaultFocus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get statsDays => $composableBuilder(
    column: $table.statsDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PersonalPreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $PersonalPreferencesTable> {
  $$PersonalPreferencesTableOrderingComposer({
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

  ColumnOrderings<int> get singleton => $composableBuilder(
    column: $table.singleton,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get heightMm => $composableBuilder(
    column: $table.heightMm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weeklyWorkouts => $composableBuilder(
    column: $table.weeklyWorkouts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyKcal => $composableBuilder(
    column: $table.dailyKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sleepTargetMinutes => $composableBuilder(
    column: $table.sleepTargetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultFocus => $composableBuilder(
    column: $table.defaultFocus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get statsDays => $composableBuilder(
    column: $table.statsDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonalPreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PersonalPreferencesTable> {
  $$PersonalPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get singleton =>
      $composableBuilder(column: $table.singleton, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get goal =>
      $composableBuilder(column: $table.goal, builder: (column) => column);

  GeneratedColumn<int> get heightMm =>
      $composableBuilder(column: $table.heightMm, builder: (column) => column);

  GeneratedColumn<int> get weeklyWorkouts => $composableBuilder(
    column: $table.weeklyWorkouts,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyKcal =>
      $composableBuilder(column: $table.dailyKcal, builder: (column) => column);

  GeneratedColumn<int> get sleepTargetMinutes => $composableBuilder(
    column: $table.sleepTargetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultFocus => $composableBuilder(
    column: $table.defaultFocus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get statsDays =>
      $composableBuilder(column: $table.statsDays, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );
}

class $$PersonalPreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PersonalPreferencesTable,
          PersonalPreferencesRecord,
          $$PersonalPreferencesTableFilterComposer,
          $$PersonalPreferencesTableOrderingComposer,
          $$PersonalPreferencesTableAnnotationComposer,
          $$PersonalPreferencesTableCreateCompanionBuilder,
          $$PersonalPreferencesTableUpdateCompanionBuilder,
          (
            PersonalPreferencesRecord,
            BaseReferences<
              _$AppDatabase,
              $PersonalPreferencesTable,
              PersonalPreferencesRecord
            >,
          ),
          PersonalPreferencesRecord,
          PrefetchHooks Function()
        > {
  $$PersonalPreferencesTableTableManager(
    _$AppDatabase db,
    $PersonalPreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonalPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonalPreferencesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PersonalPreferencesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> singleton = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> goal = const Value.absent(),
                Value<int?> heightMm = const Value.absent(),
                Value<int?> weeklyWorkouts = const Value.absent(),
                Value<int?> dailyKcal = const Value.absent(),
                Value<int?> sleepTargetMinutes = const Value.absent(),
                Value<String> defaultFocus = const Value.absent(),
                Value<int> statsDays = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersonalPreferencesCompanion(
                id: id,
                singleton: singleton,
                name: name,
                goal: goal,
                heightMm: heightMm,
                weeklyWorkouts: weeklyWorkouts,
                dailyKcal: dailyKcal,
                sleepTargetMinutes: sleepTargetMinutes,
                defaultFocus: defaultFocus,
                statsDays: statsDays,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int> singleton = const Value.absent(),
                required String name,
                required String goal,
                Value<int?> heightMm = const Value.absent(),
                Value<int?> weeklyWorkouts = const Value.absent(),
                Value<int?> dailyKcal = const Value.absent(),
                Value<int?> sleepTargetMinutes = const Value.absent(),
                required String defaultFocus,
                required int statsDays,
                required int createdAtMs,
                required int updatedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => PersonalPreferencesCompanion.insert(
                id: id,
                singleton: singleton,
                name: name,
                goal: goal,
                heightMm: heightMm,
                weeklyWorkouts: weeklyWorkouts,
                dailyKcal: dailyKcal,
                sleepTargetMinutes: sleepTargetMinutes,
                defaultFocus: defaultFocus,
                statsDays: statsDays,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $PersonalPreferencesTable,
                    PersonalPreferencesRecord
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PersonalPreferencesTable,
                    PersonalPreferencesRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PersonalPreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PersonalPreferencesTable,
      PersonalPreferencesRecord,
      $$PersonalPreferencesTableFilterComposer,
      $$PersonalPreferencesTableOrderingComposer,
      $$PersonalPreferencesTableAnnotationComposer,
      $$PersonalPreferencesTableCreateCompanionBuilder,
      $$PersonalPreferencesTableUpdateCompanionBuilder,
      (
        PersonalPreferencesRecord,
        BaseReferences<
          _$AppDatabase,
          $PersonalPreferencesTable,
          PersonalPreferencesRecord
        >,
      ),
      PersonalPreferencesRecord,
      PrefetchHooks Function()
    >;
typedef $$BodyMeasurementsTableCreateCompanionBuilder =
    BodyMeasurementsCompanion Function({
      required String id,
      required String performedOn,
      Value<int?> minuteOfDay,
      Value<int?> weightGrams,
      Value<int?> waistMm,
      required String notes,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int> rowid,
    });
typedef $$BodyMeasurementsTableUpdateCompanionBuilder =
    BodyMeasurementsCompanion Function({
      Value<String> id,
      Value<String> performedOn,
      Value<int?> minuteOfDay,
      Value<int?> weightGrams,
      Value<int?> waistMm,
      Value<String> notes,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int> rowid,
    });

class $$BodyMeasurementsTableFilterComposer
    extends Composer<_$AppDatabase, $BodyMeasurementsTable> {
  $$BodyMeasurementsTableFilterComposer({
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

  ColumnFilters<String> get performedOn => $composableBuilder(
    column: $table.performedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weightGrams => $composableBuilder(
    column: $table.weightGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get waistMm => $composableBuilder(
    column: $table.waistMm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BodyMeasurementsTableOrderingComposer
    extends Composer<_$AppDatabase, $BodyMeasurementsTable> {
  $$BodyMeasurementsTableOrderingComposer({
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

  ColumnOrderings<String> get performedOn => $composableBuilder(
    column: $table.performedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weightGrams => $composableBuilder(
    column: $table.weightGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get waistMm => $composableBuilder(
    column: $table.waistMm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BodyMeasurementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BodyMeasurementsTable> {
  $$BodyMeasurementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get performedOn => $composableBuilder(
    column: $table.performedOn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weightGrams => $composableBuilder(
    column: $table.weightGrams,
    builder: (column) => column,
  );

  GeneratedColumn<int> get waistMm =>
      $composableBuilder(column: $table.waistMm, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );
}

class $$BodyMeasurementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BodyMeasurementsTable,
          BodyMeasurementRecord,
          $$BodyMeasurementsTableFilterComposer,
          $$BodyMeasurementsTableOrderingComposer,
          $$BodyMeasurementsTableAnnotationComposer,
          $$BodyMeasurementsTableCreateCompanionBuilder,
          $$BodyMeasurementsTableUpdateCompanionBuilder,
          (
            BodyMeasurementRecord,
            BaseReferences<
              _$AppDatabase,
              $BodyMeasurementsTable,
              BodyMeasurementRecord
            >,
          ),
          BodyMeasurementRecord,
          PrefetchHooks Function()
        > {
  $$BodyMeasurementsTableTableManager(
    _$AppDatabase db,
    $BodyMeasurementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BodyMeasurementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BodyMeasurementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BodyMeasurementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> performedOn = const Value.absent(),
                Value<int?> minuteOfDay = const Value.absent(),
                Value<int?> weightGrams = const Value.absent(),
                Value<int?> waistMm = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BodyMeasurementsCompanion(
                id: id,
                performedOn: performedOn,
                minuteOfDay: minuteOfDay,
                weightGrams: weightGrams,
                waistMm: waistMm,
                notes: notes,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String performedOn,
                Value<int?> minuteOfDay = const Value.absent(),
                Value<int?> weightGrams = const Value.absent(),
                Value<int?> waistMm = const Value.absent(),
                required String notes,
                required int createdAtMs,
                required int updatedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => BodyMeasurementsCompanion.insert(
                id: id,
                performedOn: performedOn,
                minuteOfDay: minuteOfDay,
                weightGrams: weightGrams,
                waistMm: waistMm,
                notes: notes,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BodyMeasurementsTable, BodyMeasurementRecord>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $BodyMeasurementsTable,
                    BodyMeasurementRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BodyMeasurementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BodyMeasurementsTable,
      BodyMeasurementRecord,
      $$BodyMeasurementsTableFilterComposer,
      $$BodyMeasurementsTableOrderingComposer,
      $$BodyMeasurementsTableAnnotationComposer,
      $$BodyMeasurementsTableCreateCompanionBuilder,
      $$BodyMeasurementsTableUpdateCompanionBuilder,
      (
        BodyMeasurementRecord,
        BaseReferences<
          _$AppDatabase,
          $BodyMeasurementsTable,
          BodyMeasurementRecord
        >,
      ),
      BodyMeasurementRecord,
      PrefetchHooks Function()
    >;
typedef $$SleepEntriesTableCreateCompanionBuilder =
    SleepEntriesCompanion Function({
      required String id,
      required int startAtMs,
      required int endAtMs,
      required int startOffsetMinutes,
      required int endOffsetMinutes,
      Value<int?> quality,
      required String notes,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int> rowid,
    });
typedef $$SleepEntriesTableUpdateCompanionBuilder =
    SleepEntriesCompanion Function({
      Value<String> id,
      Value<int> startAtMs,
      Value<int> endAtMs,
      Value<int> startOffsetMinutes,
      Value<int> endOffsetMinutes,
      Value<int?> quality,
      Value<String> notes,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int> rowid,
    });

class $$SleepEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SleepEntriesTable> {
  $$SleepEntriesTableFilterComposer({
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

  ColumnFilters<int> get startAtMs => $composableBuilder(
    column: $table.startAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endAtMs => $composableBuilder(
    column: $table.endAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startOffsetMinutes => $composableBuilder(
    column: $table.startOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endOffsetMinutes => $composableBuilder(
    column: $table.endOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SleepEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SleepEntriesTable> {
  $$SleepEntriesTableOrderingComposer({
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

  ColumnOrderings<int> get startAtMs => $composableBuilder(
    column: $table.startAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endAtMs => $composableBuilder(
    column: $table.endAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startOffsetMinutes => $composableBuilder(
    column: $table.startOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endOffsetMinutes => $composableBuilder(
    column: $table.endOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SleepEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SleepEntriesTable> {
  $$SleepEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get startAtMs =>
      $composableBuilder(column: $table.startAtMs, builder: (column) => column);

  GeneratedColumn<int> get endAtMs =>
      $composableBuilder(column: $table.endAtMs, builder: (column) => column);

  GeneratedColumn<int> get startOffsetMinutes => $composableBuilder(
    column: $table.startOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endOffsetMinutes => $composableBuilder(
    column: $table.endOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quality =>
      $composableBuilder(column: $table.quality, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );
}

class $$SleepEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SleepEntriesTable,
          SleepEntry,
          $$SleepEntriesTableFilterComposer,
          $$SleepEntriesTableOrderingComposer,
          $$SleepEntriesTableAnnotationComposer,
          $$SleepEntriesTableCreateCompanionBuilder,
          $$SleepEntriesTableUpdateCompanionBuilder,
          (
            SleepEntry,
            BaseReferences<_$AppDatabase, $SleepEntriesTable, SleepEntry>,
          ),
          SleepEntry,
          PrefetchHooks Function()
        > {
  $$SleepEntriesTableTableManager(_$AppDatabase db, $SleepEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SleepEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SleepEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SleepEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> startAtMs = const Value.absent(),
                Value<int> endAtMs = const Value.absent(),
                Value<int> startOffsetMinutes = const Value.absent(),
                Value<int> endOffsetMinutes = const Value.absent(),
                Value<int?> quality = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SleepEntriesCompanion(
                id: id,
                startAtMs: startAtMs,
                endAtMs: endAtMs,
                startOffsetMinutes: startOffsetMinutes,
                endOffsetMinutes: endOffsetMinutes,
                quality: quality,
                notes: notes,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int startAtMs,
                required int endAtMs,
                required int startOffsetMinutes,
                required int endOffsetMinutes,
                Value<int?> quality = const Value.absent(),
                required String notes,
                required int createdAtMs,
                required int updatedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => SleepEntriesCompanion.insert(
                id: id,
                startAtMs: startAtMs,
                endAtMs: endAtMs,
                startOffsetMinutes: startOffsetMinutes,
                endOffsetMinutes: endOffsetMinutes,
                quality: quality,
                notes: notes,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SleepEntriesTable, SleepEntry>(table),
                  BaseReferences<_$AppDatabase, $SleepEntriesTable, SleepEntry>(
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

typedef $$SleepEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SleepEntriesTable,
      SleepEntry,
      $$SleepEntriesTableFilterComposer,
      $$SleepEntriesTableOrderingComposer,
      $$SleepEntriesTableAnnotationComposer,
      $$SleepEntriesTableCreateCompanionBuilder,
      $$SleepEntriesTableUpdateCompanionBuilder,
      (
        SleepEntry,
        BaseReferences<_$AppDatabase, $SleepEntriesTable, SleepEntry>,
      ),
      SleepEntry,
      PrefetchHooks Function()
    >;
typedef $$WorkoutRoutinesTableCreateCompanionBuilder =
    WorkoutRoutinesCompanion Function({
      required String id,
      required String name,
      required int createdAtMs,
      required int updatedAtMs,
      Value<int> rowid,
    });
typedef $$WorkoutRoutinesTableUpdateCompanionBuilder =
    WorkoutRoutinesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<int> rowid,
    });

final class $$WorkoutRoutinesTableReferences
    extends
        BaseReferences<_$AppDatabase, $WorkoutRoutinesTable, WorkoutRoutine> {
  $$WorkoutRoutinesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$RoutineExercisesTable, List<RoutineExercise>>
  _routineExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.routineExercises,
    aliasName: 'workout_routines__id__routine_exercises__routine_id',
  );

  $$RoutineExercisesTableProcessedTableManager get routineExercisesRefs {
    final manager = $$RoutineExercisesTableTableManager(
      $_db,
      $_db.routineExercises,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _routineExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutRoutinesTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutRoutinesTable> {
  $$WorkoutRoutinesTableFilterComposer({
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

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> routineExercisesRefs(
    Expression<bool> Function($$RoutineExercisesTableFilterComposer f) f,
  ) {
    final $$RoutineExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routineExercises,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutineExercisesTableFilterComposer(
            $db: $db,
            $table: $db.routineExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutRoutinesTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutRoutinesTable> {
  $$WorkoutRoutinesTableOrderingComposer({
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

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkoutRoutinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutRoutinesTable> {
  $$WorkoutRoutinesTableAnnotationComposer({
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

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  Expression<T> routineExercisesRefs<T extends Object>(
    Expression<T> Function($$RoutineExercisesTableAnnotationComposer a) f,
  ) {
    final $$RoutineExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routineExercises,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutineExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.routineExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutRoutinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutRoutinesTable,
          WorkoutRoutine,
          $$WorkoutRoutinesTableFilterComposer,
          $$WorkoutRoutinesTableOrderingComposer,
          $$WorkoutRoutinesTableAnnotationComposer,
          $$WorkoutRoutinesTableCreateCompanionBuilder,
          $$WorkoutRoutinesTableUpdateCompanionBuilder,
          (WorkoutRoutine, $$WorkoutRoutinesTableReferences),
          WorkoutRoutine,
          PrefetchHooks Function({bool routineExercisesRefs})
        > {
  $$WorkoutRoutinesTableTableManager(
    _$AppDatabase db,
    $WorkoutRoutinesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutRoutinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutRoutinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutRoutinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutRoutinesCompanion(
                id: id,
                name: name,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int createdAtMs,
                required int updatedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => WorkoutRoutinesCompanion.insert(
                id: id,
                name: name,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutRoutinesTable, WorkoutRoutine>(table),
                  $$WorkoutRoutinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineExercisesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (routineExercisesRefs) db.routineExercises,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (routineExercisesRefs)
                    await $_getPrefetchedData<
                      WorkoutRoutine,
                      $WorkoutRoutinesTable,
                      RoutineExercise
                    >(
                      currentTable: table,
                      referencedTable: $$WorkoutRoutinesTableReferences
                          ._routineExercisesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$WorkoutRoutinesTableReferences(
                            db,
                            table,
                            p0,
                          ).routineExercisesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.routineId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$WorkoutRoutinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutRoutinesTable,
      WorkoutRoutine,
      $$WorkoutRoutinesTableFilterComposer,
      $$WorkoutRoutinesTableOrderingComposer,
      $$WorkoutRoutinesTableAnnotationComposer,
      $$WorkoutRoutinesTableCreateCompanionBuilder,
      $$WorkoutRoutinesTableUpdateCompanionBuilder,
      (WorkoutRoutine, $$WorkoutRoutinesTableReferences),
      WorkoutRoutine,
      PrefetchHooks Function({bool routineExercisesRefs})
    >;
typedef $$RoutineExercisesTableCreateCompanionBuilder =
    RoutineExercisesCompanion Function({
      required String id,
      required String routineId,
      required String name,
      required String muscleGroup,
      required int position,
      required int targetSets,
      required int targetReps,
      required int defaultMilliLb,
      Value<int> rowid,
    });
typedef $$RoutineExercisesTableUpdateCompanionBuilder =
    RoutineExercisesCompanion Function({
      Value<String> id,
      Value<String> routineId,
      Value<String> name,
      Value<String> muscleGroup,
      Value<int> position,
      Value<int> targetSets,
      Value<int> targetReps,
      Value<int> defaultMilliLb,
      Value<int> rowid,
    });

final class $$RoutineExercisesTableReferences
    extends
        BaseReferences<_$AppDatabase, $RoutineExercisesTable, RoutineExercise> {
  $$RoutineExercisesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutRoutinesTable _routineIdTable(_$AppDatabase db) => db
      .workoutRoutines
      .createAlias('routine_exercises__routine_id__workout_routines__id');

  $$WorkoutRoutinesTableProcessedTableManager get routineId {
    final $_column = $_itemColumn<String>('routine_id')!;

    final manager = $$WorkoutRoutinesTableTableManager(
      $_db,
      $_db.workoutRoutines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RoutineExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $RoutineExercisesTable> {
  $$RoutineExercisesTableFilterComposer({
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

  ColumnFilters<String> get muscleGroup => $composableBuilder(
    column: $table.muscleGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetSets => $composableBuilder(
    column: $table.targetSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultMilliLb => $composableBuilder(
    column: $table.defaultMilliLb,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutRoutinesTableFilterComposer get routineId {
    final $$WorkoutRoutinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.workoutRoutines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutRoutinesTableFilterComposer(
            $db: $db,
            $table: $db.workoutRoutines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutineExercisesTable> {
  $$RoutineExercisesTableOrderingComposer({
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

  ColumnOrderings<String> get muscleGroup => $composableBuilder(
    column: $table.muscleGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetSets => $composableBuilder(
    column: $table.targetSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultMilliLb => $composableBuilder(
    column: $table.defaultMilliLb,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutRoutinesTableOrderingComposer get routineId {
    final $$WorkoutRoutinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.workoutRoutines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutRoutinesTableOrderingComposer(
            $db: $db,
            $table: $db.workoutRoutines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutineExercisesTable> {
  $$RoutineExercisesTableAnnotationComposer({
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

  GeneratedColumn<String> get muscleGroup => $composableBuilder(
    column: $table.muscleGroup,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get targetSets => $composableBuilder(
    column: $table.targetSets,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultMilliLb => $composableBuilder(
    column: $table.defaultMilliLb,
    builder: (column) => column,
  );

  $$WorkoutRoutinesTableAnnotationComposer get routineId {
    final $$WorkoutRoutinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.workoutRoutines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutRoutinesTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutRoutines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutineExercisesTable,
          RoutineExercise,
          $$RoutineExercisesTableFilterComposer,
          $$RoutineExercisesTableOrderingComposer,
          $$RoutineExercisesTableAnnotationComposer,
          $$RoutineExercisesTableCreateCompanionBuilder,
          $$RoutineExercisesTableUpdateCompanionBuilder,
          (RoutineExercise, $$RoutineExercisesTableReferences),
          RoutineExercise,
          PrefetchHooks Function({bool routineId})
        > {
  $$RoutineExercisesTableTableManager(
    _$AppDatabase db,
    $RoutineExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutineExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutineExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutineExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> routineId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> muscleGroup = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> targetSets = const Value.absent(),
                Value<int> targetReps = const Value.absent(),
                Value<int> defaultMilliLb = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineExercisesCompanion(
                id: id,
                routineId: routineId,
                name: name,
                muscleGroup: muscleGroup,
                position: position,
                targetSets: targetSets,
                targetReps: targetReps,
                defaultMilliLb: defaultMilliLb,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String routineId,
                required String name,
                required String muscleGroup,
                required int position,
                required int targetSets,
                required int targetReps,
                required int defaultMilliLb,
                Value<int> rowid = const Value.absent(),
              }) => RoutineExercisesCompanion.insert(
                id: id,
                routineId: routineId,
                name: name,
                muscleGroup: muscleGroup,
                position: position,
                targetSets: targetSets,
                targetReps: targetReps,
                defaultMilliLb: defaultMilliLb,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoutineExercisesTable, RoutineExercise>(table),
                  $$RoutineExercisesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineId = false}) {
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
                    if (routineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.routineId,
                        referencedTable: $$RoutineExercisesTableReferences
                            ._routineIdTable(db),
                        referencedColumn: $$RoutineExercisesTableReferences
                            ._routineIdTable(db)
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

typedef $$RoutineExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutineExercisesTable,
      RoutineExercise,
      $$RoutineExercisesTableFilterComposer,
      $$RoutineExercisesTableOrderingComposer,
      $$RoutineExercisesTableAnnotationComposer,
      $$RoutineExercisesTableCreateCompanionBuilder,
      $$RoutineExercisesTableUpdateCompanionBuilder,
      (RoutineExercise, $$RoutineExercisesTableReferences),
      RoutineExercise,
      PrefetchHooks Function({bool routineId})
    >;
typedef $$FoodsTableCreateCompanionBuilder = FoodsCompanion Function({
  required String id,
  required String name,
  required String serving,
  required int kcal,
  Value<int?> proteinMilliG,
  Value<int?> carbsMilliG,
  Value<int?> fatMilliG,
  required int updatedAtMs,
  Value<int> rowid,
});
typedef $$FoodsTableUpdateCompanionBuilder = FoodsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> serving,
  Value<int> kcal,
  Value<int?> proteinMilliG,
  Value<int?> carbsMilliG,
  Value<int?> fatMilliG,
  Value<int> updatedAtMs,
  Value<int> rowid,
});

class $$FoodsTableFilterComposer extends Composer<_$AppDatabase, $FoodsTable> {
  $$FoodsTableFilterComposer({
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

  ColumnFilters<String> get serving => $composableBuilder(
    column: $table.serving,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get proteinMilliG => $composableBuilder(
    column: $table.proteinMilliG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get carbsMilliG => $composableBuilder(
    column: $table.carbsMilliG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fatMilliG => $composableBuilder(
    column: $table.fatMilliG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FoodsTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodsTable> {
  $$FoodsTableOrderingComposer({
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

  ColumnOrderings<String> get serving => $composableBuilder(
    column: $table.serving,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get proteinMilliG => $composableBuilder(
    column: $table.proteinMilliG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get carbsMilliG => $composableBuilder(
    column: $table.carbsMilliG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fatMilliG => $composableBuilder(
    column: $table.fatMilliG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FoodsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodsTable> {
  $$FoodsTableAnnotationComposer({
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

  GeneratedColumn<String> get serving =>
      $composableBuilder(column: $table.serving, builder: (column) => column);

  GeneratedColumn<int> get kcal =>
      $composableBuilder(column: $table.kcal, builder: (column) => column);

  GeneratedColumn<int> get proteinMilliG => $composableBuilder(
    column: $table.proteinMilliG,
    builder: (column) => column,
  );

  GeneratedColumn<int> get carbsMilliG => $composableBuilder(
    column: $table.carbsMilliG,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fatMilliG =>
      $composableBuilder(column: $table.fatMilliG, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );
}

class $$FoodsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoodsTable,
          Food,
          $$FoodsTableFilterComposer,
          $$FoodsTableOrderingComposer,
          $$FoodsTableAnnotationComposer,
          $$FoodsTableCreateCompanionBuilder,
          $$FoodsTableUpdateCompanionBuilder,
          (Food, BaseReferences<_$AppDatabase, $FoodsTable, Food>),
          Food,
          PrefetchHooks Function()
        > {
  $$FoodsTableTableManager(_$AppDatabase db, $FoodsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> serving = const Value.absent(),
                Value<int> kcal = const Value.absent(),
                Value<int?> proteinMilliG = const Value.absent(),
                Value<int?> carbsMilliG = const Value.absent(),
                Value<int?> fatMilliG = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoodsCompanion(
                id: id,
                name: name,
                serving: serving,
                kcal: kcal,
                proteinMilliG: proteinMilliG,
                carbsMilliG: carbsMilliG,
                fatMilliG: fatMilliG,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String serving,
                required int kcal,
                Value<int?> proteinMilliG = const Value.absent(),
                Value<int?> carbsMilliG = const Value.absent(),
                Value<int?> fatMilliG = const Value.absent(),
                required int updatedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => FoodsCompanion.insert(
                id: id,
                name: name,
                serving: serving,
                kcal: kcal,
                proteinMilliG: proteinMilliG,
                carbsMilliG: carbsMilliG,
                fatMilliG: fatMilliG,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoodsTable, Food>(table),
                  BaseReferences<_$AppDatabase, $FoodsTable, Food>(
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

typedef $$FoodsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoodsTable,
      Food,
      $$FoodsTableFilterComposer,
      $$FoodsTableOrderingComposer,
      $$FoodsTableAnnotationComposer,
      $$FoodsTableCreateCompanionBuilder,
      $$FoodsTableUpdateCompanionBuilder,
      (Food, BaseReferences<_$AppDatabase, $FoodsTable, Food>),
      Food,
      PrefetchHooks Function()
    >;
typedef $$WaterEntriesTableCreateCompanionBuilder =
    WaterEntriesCompanion Function({
      required String id,
      required String performedOn,
      required int minuteOfDay,
      required int amountMl,
      required int createdAtMs,
      Value<int> rowid,
    });
typedef $$WaterEntriesTableUpdateCompanionBuilder =
    WaterEntriesCompanion Function({
      Value<String> id,
      Value<String> performedOn,
      Value<int> minuteOfDay,
      Value<int> amountMl,
      Value<int> createdAtMs,
      Value<int> rowid,
    });

class $$WaterEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $WaterEntriesTable> {
  $$WaterEntriesTableFilterComposer({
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

  ColumnFilters<String> get performedOn => $composableBuilder(
    column: $table.performedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMl => $composableBuilder(
    column: $table.amountMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WaterEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $WaterEntriesTable> {
  $$WaterEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get performedOn => $composableBuilder(
    column: $table.performedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMl => $composableBuilder(
    column: $table.amountMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WaterEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WaterEntriesTable> {
  $$WaterEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get performedOn => $composableBuilder(
    column: $table.performedOn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountMl =>
      $composableBuilder(column: $table.amountMl, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );
}

class $$WaterEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WaterEntriesTable,
          WaterEntry,
          $$WaterEntriesTableFilterComposer,
          $$WaterEntriesTableOrderingComposer,
          $$WaterEntriesTableAnnotationComposer,
          $$WaterEntriesTableCreateCompanionBuilder,
          $$WaterEntriesTableUpdateCompanionBuilder,
          (
            WaterEntry,
            BaseReferences<_$AppDatabase, $WaterEntriesTable, WaterEntry>,
          ),
          WaterEntry,
          PrefetchHooks Function()
        > {
  $$WaterEntriesTableTableManager(_$AppDatabase db, $WaterEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WaterEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WaterEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WaterEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> performedOn = const Value.absent(),
                Value<int> minuteOfDay = const Value.absent(),
                Value<int> amountMl = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WaterEntriesCompanion(
                id: id,
                performedOn: performedOn,
                minuteOfDay: minuteOfDay,
                amountMl: amountMl,
                createdAtMs: createdAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String performedOn,
                required int minuteOfDay,
                required int amountMl,
                required int createdAtMs,
                Value<int> rowid = const Value.absent(),
              }) => WaterEntriesCompanion.insert(
                id: id,
                performedOn: performedOn,
                minuteOfDay: minuteOfDay,
                amountMl: amountMl,
                createdAtMs: createdAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WaterEntriesTable, WaterEntry>(table),
                  BaseReferences<_$AppDatabase, $WaterEntriesTable, WaterEntry>(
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

typedef $$WaterEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WaterEntriesTable,
      WaterEntry,
      $$WaterEntriesTableFilterComposer,
      $$WaterEntriesTableOrderingComposer,
      $$WaterEntriesTableAnnotationComposer,
      $$WaterEntriesTableCreateCompanionBuilder,
      $$WaterEntriesTableUpdateCompanionBuilder,
      (
        WaterEntry,
        BaseReferences<_$AppDatabase, $WaterEntriesTable, WaterEntry>,
      ),
      WaterEntry,
      PrefetchHooks Function()
    >;
typedef $$PulseWindowsTableCreateCompanionBuilder =
    PulseWindowsCompanion Function({
      required String id,
      required String activityId,
      required String activityKind,
      required int startAtMs,
      Value<int?> endAtMs,
      Value<int> rowid,
    });
typedef $$PulseWindowsTableUpdateCompanionBuilder =
    PulseWindowsCompanion Function({
      Value<String> id,
      Value<String> activityId,
      Value<String> activityKind,
      Value<int> startAtMs,
      Value<int?> endAtMs,
      Value<int> rowid,
    });

class $$PulseWindowsTableFilterComposer
    extends Composer<_$AppDatabase, $PulseWindowsTable> {
  $$PulseWindowsTableFilterComposer({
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

  ColumnFilters<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityKind => $composableBuilder(
    column: $table.activityKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startAtMs => $composableBuilder(
    column: $table.startAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endAtMs => $composableBuilder(
    column: $table.endAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PulseWindowsTableOrderingComposer
    extends Composer<_$AppDatabase, $PulseWindowsTable> {
  $$PulseWindowsTableOrderingComposer({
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

  ColumnOrderings<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityKind => $composableBuilder(
    column: $table.activityKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startAtMs => $composableBuilder(
    column: $table.startAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endAtMs => $composableBuilder(
    column: $table.endAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PulseWindowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PulseWindowsTable> {
  $$PulseWindowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activityKind => $composableBuilder(
    column: $table.activityKind,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startAtMs =>
      $composableBuilder(column: $table.startAtMs, builder: (column) => column);

  GeneratedColumn<int> get endAtMs =>
      $composableBuilder(column: $table.endAtMs, builder: (column) => column);
}

class $$PulseWindowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PulseWindowsTable,
          PulseWindow,
          $$PulseWindowsTableFilterComposer,
          $$PulseWindowsTableOrderingComposer,
          $$PulseWindowsTableAnnotationComposer,
          $$PulseWindowsTableCreateCompanionBuilder,
          $$PulseWindowsTableUpdateCompanionBuilder,
          (
            PulseWindow,
            BaseReferences<_$AppDatabase, $PulseWindowsTable, PulseWindow>,
          ),
          PulseWindow,
          PrefetchHooks Function()
        > {
  $$PulseWindowsTableTableManager(_$AppDatabase db, $PulseWindowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PulseWindowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PulseWindowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PulseWindowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<String> activityKind = const Value.absent(),
                Value<int> startAtMs = const Value.absent(),
                Value<int?> endAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PulseWindowsCompanion(
                id: id,
                activityId: activityId,
                activityKind: activityKind,
                startAtMs: startAtMs,
                endAtMs: endAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String activityId,
                required String activityKind,
                required int startAtMs,
                Value<int?> endAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PulseWindowsCompanion.insert(
                id: id,
                activityId: activityId,
                activityKind: activityKind,
                startAtMs: startAtMs,
                endAtMs: endAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PulseWindowsTable, PulseWindow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PulseWindowsTable,
                    PulseWindow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PulseWindowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PulseWindowsTable,
      PulseWindow,
      $$PulseWindowsTableFilterComposer,
      $$PulseWindowsTableOrderingComposer,
      $$PulseWindowsTableAnnotationComposer,
      $$PulseWindowsTableCreateCompanionBuilder,
      $$PulseWindowsTableUpdateCompanionBuilder,
      (
        PulseWindow,
        BaseReferences<_$AppDatabase, $PulseWindowsTable, PulseWindow>,
      ),
      PulseWindow,
      PrefetchHooks Function()
    >;
typedef $$LocalRemindersTableCreateCompanionBuilder =
    LocalRemindersCompanion Function({
      required String id,
      Value<bool> enabled,
      required int minuteOfDay,
      required int updatedAtMs,
      Value<int> rowid,
    });
typedef $$LocalRemindersTableUpdateCompanionBuilder =
    LocalRemindersCompanion Function({
      Value<String> id,
      Value<bool> enabled,
      Value<int> minuteOfDay,
      Value<int> updatedAtMs,
      Value<int> rowid,
    });

class $$LocalRemindersTableFilterComposer
    extends Composer<_$AppDatabase, $LocalRemindersTable> {
  $$LocalRemindersTableFilterComposer({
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

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalRemindersTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalRemindersTable> {
  $$LocalRemindersTableOrderingComposer({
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

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalRemindersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalRemindersTable> {
  $$LocalRemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );
}

class $$LocalRemindersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalRemindersTable,
          LocalReminder,
          $$LocalRemindersTableFilterComposer,
          $$LocalRemindersTableOrderingComposer,
          $$LocalRemindersTableAnnotationComposer,
          $$LocalRemindersTableCreateCompanionBuilder,
          $$LocalRemindersTableUpdateCompanionBuilder,
          (
            LocalReminder,
            BaseReferences<_$AppDatabase, $LocalRemindersTable, LocalReminder>,
          ),
          LocalReminder,
          PrefetchHooks Function()
        > {
  $$LocalRemindersTableTableManager(
    _$AppDatabase db,
    $LocalRemindersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalRemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalRemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalRemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> minuteOfDay = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalRemindersCompanion(
                id: id,
                enabled: enabled,
                minuteOfDay: minuteOfDay,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> enabled = const Value.absent(),
                required int minuteOfDay,
                required int updatedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => LocalRemindersCompanion.insert(
                id: id,
                enabled: enabled,
                minuteOfDay: minuteOfDay,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalRemindersTable, LocalReminder>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalRemindersTable,
                    LocalReminder
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalRemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalRemindersTable,
      LocalReminder,
      $$LocalRemindersTableFilterComposer,
      $$LocalRemindersTableOrderingComposer,
      $$LocalRemindersTableAnnotationComposer,
      $$LocalRemindersTableCreateCompanionBuilder,
      $$LocalRemindersTableUpdateCompanionBuilder,
      (
        LocalReminder,
        BaseReferences<_$AppDatabase, $LocalRemindersTable, LocalReminder>,
      ),
      LocalReminder,
      PrefetchHooks Function()
    >;
typedef $$WearReceiptsTableCreateCompanionBuilder =
    WearReceiptsCompanion Function({
      required String id,
      required int revision,
      required String payloadJson,
      required String sha256,
      required String state,
      required String kind,
      Value<int> rowid,
    });
typedef $$WearReceiptsTableUpdateCompanionBuilder =
    WearReceiptsCompanion Function({
      Value<String> id,
      Value<int> revision,
      Value<String> payloadJson,
      Value<String> sha256,
      Value<String> state,
      Value<String> kind,
      Value<int> rowid,
    });

class $$WearReceiptsTableFilterComposer
    extends Composer<_$AppDatabase, $WearReceiptsTable> {
  $$WearReceiptsTableFilterComposer({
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

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WearReceiptsTableOrderingComposer
    extends Composer<_$AppDatabase, $WearReceiptsTable> {
  $$WearReceiptsTableOrderingComposer({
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

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WearReceiptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WearReceiptsTable> {
  $$WearReceiptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);
}

class $$WearReceiptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WearReceiptsTable,
          WearReceipt,
          $$WearReceiptsTableFilterComposer,
          $$WearReceiptsTableOrderingComposer,
          $$WearReceiptsTableAnnotationComposer,
          $$WearReceiptsTableCreateCompanionBuilder,
          $$WearReceiptsTableUpdateCompanionBuilder,
          (
            WearReceipt,
            BaseReferences<_$AppDatabase, $WearReceiptsTable, WearReceipt>,
          ),
          WearReceipt,
          PrefetchHooks Function()
        > {
  $$WearReceiptsTableTableManager(_$AppDatabase db, $WearReceiptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WearReceiptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WearReceiptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WearReceiptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WearReceiptsCompanion(
                id: id,
                revision: revision,
                payloadJson: payloadJson,
                sha256: sha256,
                state: state,
                kind: kind,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int revision,
                required String payloadJson,
                required String sha256,
                required String state,
                required String kind,
                Value<int> rowid = const Value.absent(),
              }) => WearReceiptsCompanion.insert(
                id: id,
                revision: revision,
                payloadJson: payloadJson,
                sha256: sha256,
                state: state,
                kind: kind,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WearReceiptsTable, WearReceipt>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WearReceiptsTable,
                    WearReceipt
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WearReceiptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WearReceiptsTable,
      WearReceipt,
      $$WearReceiptsTableFilterComposer,
      $$WearReceiptsTableOrderingComposer,
      $$WearReceiptsTableAnnotationComposer,
      $$WearReceiptsTableCreateCompanionBuilder,
      $$WearReceiptsTableUpdateCompanionBuilder,
      (
        WearReceipt,
        BaseReferences<_$AppDatabase, $WearReceiptsTable, WearReceipt>,
      ),
      WearReceipt,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$WorkoutSessionsTableTableManager get workoutSessions =>
      $$WorkoutSessionsTableTableManager(_db, _db.workoutSessions);
  $$ExerciseCatalogTableTableManager get exerciseCatalog =>
      $$ExerciseCatalogTableTableManager(_db, _db.exerciseCatalog);
  $$SessionExercisesTableTableManager get sessionExercises =>
      $$SessionExercisesTableTableManager(_db, _db.sessionExercises);
  $$WorkoutSetsTableTableManager get workoutSets =>
      $$WorkoutSetsTableTableManager(_db, _db.workoutSets);
  $$LocalMetadataTableTableManager get localMetadata =>
      $$LocalMetadataTableTableManager(_db, _db.localMetadata);
  $$PendingOperationsTableTableManager get pendingOperations =>
      $$PendingOperationsTableTableManager(_db, _db.pendingOperations);
  $$RunSessionsTableTableManager get runSessions =>
      $$RunSessionsTableTableManager(_db, _db.runSessions);
  $$RunPointsTableTableManager get runPoints =>
      $$RunPointsTableTableManager(_db, _db.runPoints);
  $$MealMenusTableTableManager get mealMenus =>
      $$MealMenusTableTableManager(_db, _db.mealMenus);
  $$MealEntriesTableTableManager get mealEntries =>
      $$MealEntriesTableTableManager(_db, _db.mealEntries);
  $$HeartSamplesTableTableManager get heartSamples =>
      $$HeartSamplesTableTableManager(_db, _db.heartSamples);
  $$HealthRecordsTableTableManager get healthRecords =>
      $$HealthRecordsTableTableManager(_db, _db.healthRecords);
  $$HealthImportJobsTableTableManager get healthImportJobs =>
      $$HealthImportJobsTableTableManager(_db, _db.healthImportJobs);
  $$HealthImportStagingTableTableManager get healthImportStaging =>
      $$HealthImportStagingTableTableManager(_db, _db.healthImportStaging);
  $$HealthHeartSamplesTableTableManager get healthHeartSamples =>
      $$HealthHeartSamplesTableTableManager(_db, _db.healthHeartSamples);
  $$PersonalPreferencesTableTableManager get personalPreferences =>
      $$PersonalPreferencesTableTableManager(_db, _db.personalPreferences);
  $$BodyMeasurementsTableTableManager get bodyMeasurements =>
      $$BodyMeasurementsTableTableManager(_db, _db.bodyMeasurements);
  $$SleepEntriesTableTableManager get sleepEntries =>
      $$SleepEntriesTableTableManager(_db, _db.sleepEntries);
  $$WorkoutRoutinesTableTableManager get workoutRoutines =>
      $$WorkoutRoutinesTableTableManager(_db, _db.workoutRoutines);
  $$RoutineExercisesTableTableManager get routineExercises =>
      $$RoutineExercisesTableTableManager(_db, _db.routineExercises);
  $$FoodsTableTableManager get foods =>
      $$FoodsTableTableManager(_db, _db.foods);
  $$WaterEntriesTableTableManager get waterEntries =>
      $$WaterEntriesTableTableManager(_db, _db.waterEntries);
  $$PulseWindowsTableTableManager get pulseWindows =>
      $$PulseWindowsTableTableManager(_db, _db.pulseWindows);
  $$LocalRemindersTableTableManager get localReminders =>
      $$LocalRemindersTableTableManager(_db, _db.localReminders);
  $$WearReceiptsTableTableManager get wearReceipts =>
      $$WearReceiptsTableTableManager(_db, _db.wearReceipts);
}
