// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $MembershipsTable extends Memberships
    with TableInfo<$MembershipsTable, Membership> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MembershipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _suspendedMeta = const VerificationMeta(
    'suspended',
  );
  @override
  late final GeneratedColumn<bool> suspended = GeneratedColumn<bool>(
    'suspended',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("suspended" IN (0, 1))',
    ),
  );
  static const VerificationMeta _scheduleModeMeta = const VerificationMeta(
    'scheduleMode',
  );
  @override
  late final GeneratedColumn<String> scheduleMode = GeneratedColumn<String>(
    'schedule_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitLabelMeta = const VerificationMeta(
    'unitLabel',
  );
  @override
  late final GeneratedColumn<String> unitLabel = GeneratedColumn<String>(
    'unit_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractIdMeta = const VerificationMeta(
    'contractId',
  );
  @override
  late final GeneratedColumn<String> contractId = GeneratedColumn<String>(
    'contract_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractNameMeta = const VerificationMeta(
    'contractName',
  );
  @override
  late final GeneratedColumn<String> contractName = GeneratedColumn<String>(
    'contract_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractTimezoneMeta = const VerificationMeta(
    'contractTimezone',
  );
  @override
  late final GeneratedColumn<String> contractTimezone = GeneratedColumn<String>(
    'contract_timezone',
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
  static const VerificationMeta _maxPrimaryPerUnitMeta = const VerificationMeta(
    'maxPrimaryPerUnit',
  );
  @override
  late final GeneratedColumn<int> maxPrimaryPerUnit = GeneratedColumn<int>(
    'max_primary_per_unit',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxSecondaryPerUnitMeta =
      const VerificationMeta('maxSecondaryPerUnit');
  @override
  late final GeneratedColumn<int> maxSecondaryPerUnit = GeneratedColumn<int>(
    'max_secondary_per_unit',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxEmployeePerUnitMeta =
      const VerificationMeta('maxEmployeePerUnit');
  @override
  late final GeneratedColumn<int> maxEmployeePerUnit = GeneratedColumn<int>(
    'max_employee_per_unit',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    role,
    suspended,
    scheduleMode,
    unitId,
    unitLabel,
    contractId,
    contractName,
    contractTimezone,
    position,
    maxPrimaryPerUnit,
    maxSecondaryPerUnit,
    maxEmployeePerUnit,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'memberships';
  @override
  VerificationContext validateIntegrity(
    Insertable<Membership> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('suspended')) {
      context.handle(
        _suspendedMeta,
        suspended.isAcceptableOrUnknown(data['suspended']!, _suspendedMeta),
      );
    } else if (isInserting) {
      context.missing(_suspendedMeta);
    }
    if (data.containsKey('schedule_mode')) {
      context.handle(
        _scheduleModeMeta,
        scheduleMode.isAcceptableOrUnknown(
          data['schedule_mode']!,
          _scheduleModeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduleModeMeta);
    }
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_unitIdMeta);
    }
    if (data.containsKey('unit_label')) {
      context.handle(
        _unitLabelMeta,
        unitLabel.isAcceptableOrUnknown(data['unit_label']!, _unitLabelMeta),
      );
    } else if (isInserting) {
      context.missing(_unitLabelMeta);
    }
    if (data.containsKey('contract_id')) {
      context.handle(
        _contractIdMeta,
        contractId.isAcceptableOrUnknown(data['contract_id']!, _contractIdMeta),
      );
    } else if (isInserting) {
      context.missing(_contractIdMeta);
    }
    if (data.containsKey('contract_name')) {
      context.handle(
        _contractNameMeta,
        contractName.isAcceptableOrUnknown(
          data['contract_name']!,
          _contractNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contractNameMeta);
    }
    if (data.containsKey('contract_timezone')) {
      context.handle(
        _contractTimezoneMeta,
        contractTimezone.isAcceptableOrUnknown(
          data['contract_timezone']!,
          _contractTimezoneMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contractTimezoneMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('max_primary_per_unit')) {
      context.handle(
        _maxPrimaryPerUnitMeta,
        maxPrimaryPerUnit.isAcceptableOrUnknown(
          data['max_primary_per_unit']!,
          _maxPrimaryPerUnitMeta,
        ),
      );
    }
    if (data.containsKey('max_secondary_per_unit')) {
      context.handle(
        _maxSecondaryPerUnitMeta,
        maxSecondaryPerUnit.isAcceptableOrUnknown(
          data['max_secondary_per_unit']!,
          _maxSecondaryPerUnitMeta,
        ),
      );
    }
    if (data.containsKey('max_employee_per_unit')) {
      context.handle(
        _maxEmployeePerUnitMeta,
        maxEmployeePerUnit.isAcceptableOrUnknown(
          data['max_employee_per_unit']!,
          _maxEmployeePerUnitMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Membership map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Membership(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      suspended: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}suspended'],
      )!,
      scheduleMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_mode'],
      )!,
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      )!,
      unitLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_label'],
      )!,
      contractId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contract_id'],
      )!,
      contractName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contract_name'],
      )!,
      contractTimezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contract_timezone'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      maxPrimaryPerUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_primary_per_unit'],
      ),
      maxSecondaryPerUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_secondary_per_unit'],
      ),
      maxEmployeePerUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_employee_per_unit'],
      ),
    );
  }

  @override
  $MembershipsTable createAlias(String alias) {
    return $MembershipsTable(attachedDatabase, alias);
  }
}

class Membership extends DataClass implements Insertable<Membership> {
  final String id;
  final String role;
  final bool suspended;

  /// "always" or "scheduled" (only within [ScheduleWindows]).
  final String scheduleMode;
  final String unitId;
  final String unitLabel;
  final String contractId;
  final String contractName;

  /// IANA zone the schedule is written in.
  final String contractTimezone;

  /// The API's order.
  final int position;

  /// The contract's limits per role in a unit (suspended members count); null
  /// until the first sync of schema 5.
  final int? maxPrimaryPerUnit;
  final int? maxSecondaryPerUnit;
  final int? maxEmployeePerUnit;
  const Membership({
    required this.id,
    required this.role,
    required this.suspended,
    required this.scheduleMode,
    required this.unitId,
    required this.unitLabel,
    required this.contractId,
    required this.contractName,
    required this.contractTimezone,
    required this.position,
    this.maxPrimaryPerUnit,
    this.maxSecondaryPerUnit,
    this.maxEmployeePerUnit,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['role'] = Variable<String>(role);
    map['suspended'] = Variable<bool>(suspended);
    map['schedule_mode'] = Variable<String>(scheduleMode);
    map['unit_id'] = Variable<String>(unitId);
    map['unit_label'] = Variable<String>(unitLabel);
    map['contract_id'] = Variable<String>(contractId);
    map['contract_name'] = Variable<String>(contractName);
    map['contract_timezone'] = Variable<String>(contractTimezone);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || maxPrimaryPerUnit != null) {
      map['max_primary_per_unit'] = Variable<int>(maxPrimaryPerUnit);
    }
    if (!nullToAbsent || maxSecondaryPerUnit != null) {
      map['max_secondary_per_unit'] = Variable<int>(maxSecondaryPerUnit);
    }
    if (!nullToAbsent || maxEmployeePerUnit != null) {
      map['max_employee_per_unit'] = Variable<int>(maxEmployeePerUnit);
    }
    return map;
  }

  MembershipsCompanion toCompanion(bool nullToAbsent) {
    return MembershipsCompanion(
      id: Value(id),
      role: Value(role),
      suspended: Value(suspended),
      scheduleMode: Value(scheduleMode),
      unitId: Value(unitId),
      unitLabel: Value(unitLabel),
      contractId: Value(contractId),
      contractName: Value(contractName),
      contractTimezone: Value(contractTimezone),
      position: Value(position),
      maxPrimaryPerUnit: maxPrimaryPerUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(maxPrimaryPerUnit),
      maxSecondaryPerUnit: maxSecondaryPerUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(maxSecondaryPerUnit),
      maxEmployeePerUnit: maxEmployeePerUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(maxEmployeePerUnit),
    );
  }

  factory Membership.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Membership(
      id: serializer.fromJson<String>(json['id']),
      role: serializer.fromJson<String>(json['role']),
      suspended: serializer.fromJson<bool>(json['suspended']),
      scheduleMode: serializer.fromJson<String>(json['scheduleMode']),
      unitId: serializer.fromJson<String>(json['unitId']),
      unitLabel: serializer.fromJson<String>(json['unitLabel']),
      contractId: serializer.fromJson<String>(json['contractId']),
      contractName: serializer.fromJson<String>(json['contractName']),
      contractTimezone: serializer.fromJson<String>(json['contractTimezone']),
      position: serializer.fromJson<int>(json['position']),
      maxPrimaryPerUnit: serializer.fromJson<int?>(json['maxPrimaryPerUnit']),
      maxSecondaryPerUnit: serializer.fromJson<int?>(
        json['maxSecondaryPerUnit'],
      ),
      maxEmployeePerUnit: serializer.fromJson<int?>(json['maxEmployeePerUnit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'role': serializer.toJson<String>(role),
      'suspended': serializer.toJson<bool>(suspended),
      'scheduleMode': serializer.toJson<String>(scheduleMode),
      'unitId': serializer.toJson<String>(unitId),
      'unitLabel': serializer.toJson<String>(unitLabel),
      'contractId': serializer.toJson<String>(contractId),
      'contractName': serializer.toJson<String>(contractName),
      'contractTimezone': serializer.toJson<String>(contractTimezone),
      'position': serializer.toJson<int>(position),
      'maxPrimaryPerUnit': serializer.toJson<int?>(maxPrimaryPerUnit),
      'maxSecondaryPerUnit': serializer.toJson<int?>(maxSecondaryPerUnit),
      'maxEmployeePerUnit': serializer.toJson<int?>(maxEmployeePerUnit),
    };
  }

  Membership copyWith({
    String? id,
    String? role,
    bool? suspended,
    String? scheduleMode,
    String? unitId,
    String? unitLabel,
    String? contractId,
    String? contractName,
    String? contractTimezone,
    int? position,
    Value<int?> maxPrimaryPerUnit = const Value.absent(),
    Value<int?> maxSecondaryPerUnit = const Value.absent(),
    Value<int?> maxEmployeePerUnit = const Value.absent(),
  }) => Membership(
    id: id ?? this.id,
    role: role ?? this.role,
    suspended: suspended ?? this.suspended,
    scheduleMode: scheduleMode ?? this.scheduleMode,
    unitId: unitId ?? this.unitId,
    unitLabel: unitLabel ?? this.unitLabel,
    contractId: contractId ?? this.contractId,
    contractName: contractName ?? this.contractName,
    contractTimezone: contractTimezone ?? this.contractTimezone,
    position: position ?? this.position,
    maxPrimaryPerUnit: maxPrimaryPerUnit.present
        ? maxPrimaryPerUnit.value
        : this.maxPrimaryPerUnit,
    maxSecondaryPerUnit: maxSecondaryPerUnit.present
        ? maxSecondaryPerUnit.value
        : this.maxSecondaryPerUnit,
    maxEmployeePerUnit: maxEmployeePerUnit.present
        ? maxEmployeePerUnit.value
        : this.maxEmployeePerUnit,
  );
  Membership copyWithCompanion(MembershipsCompanion data) {
    return Membership(
      id: data.id.present ? data.id.value : this.id,
      role: data.role.present ? data.role.value : this.role,
      suspended: data.suspended.present ? data.suspended.value : this.suspended,
      scheduleMode: data.scheduleMode.present
          ? data.scheduleMode.value
          : this.scheduleMode,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      unitLabel: data.unitLabel.present ? data.unitLabel.value : this.unitLabel,
      contractId: data.contractId.present
          ? data.contractId.value
          : this.contractId,
      contractName: data.contractName.present
          ? data.contractName.value
          : this.contractName,
      contractTimezone: data.contractTimezone.present
          ? data.contractTimezone.value
          : this.contractTimezone,
      position: data.position.present ? data.position.value : this.position,
      maxPrimaryPerUnit: data.maxPrimaryPerUnit.present
          ? data.maxPrimaryPerUnit.value
          : this.maxPrimaryPerUnit,
      maxSecondaryPerUnit: data.maxSecondaryPerUnit.present
          ? data.maxSecondaryPerUnit.value
          : this.maxSecondaryPerUnit,
      maxEmployeePerUnit: data.maxEmployeePerUnit.present
          ? data.maxEmployeePerUnit.value
          : this.maxEmployeePerUnit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Membership(')
          ..write('id: $id, ')
          ..write('role: $role, ')
          ..write('suspended: $suspended, ')
          ..write('scheduleMode: $scheduleMode, ')
          ..write('unitId: $unitId, ')
          ..write('unitLabel: $unitLabel, ')
          ..write('contractId: $contractId, ')
          ..write('contractName: $contractName, ')
          ..write('contractTimezone: $contractTimezone, ')
          ..write('position: $position, ')
          ..write('maxPrimaryPerUnit: $maxPrimaryPerUnit, ')
          ..write('maxSecondaryPerUnit: $maxSecondaryPerUnit, ')
          ..write('maxEmployeePerUnit: $maxEmployeePerUnit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    role,
    suspended,
    scheduleMode,
    unitId,
    unitLabel,
    contractId,
    contractName,
    contractTimezone,
    position,
    maxPrimaryPerUnit,
    maxSecondaryPerUnit,
    maxEmployeePerUnit,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Membership &&
          other.id == this.id &&
          other.role == this.role &&
          other.suspended == this.suspended &&
          other.scheduleMode == this.scheduleMode &&
          other.unitId == this.unitId &&
          other.unitLabel == this.unitLabel &&
          other.contractId == this.contractId &&
          other.contractName == this.contractName &&
          other.contractTimezone == this.contractTimezone &&
          other.position == this.position &&
          other.maxPrimaryPerUnit == this.maxPrimaryPerUnit &&
          other.maxSecondaryPerUnit == this.maxSecondaryPerUnit &&
          other.maxEmployeePerUnit == this.maxEmployeePerUnit);
}

class MembershipsCompanion extends UpdateCompanion<Membership> {
  final Value<String> id;
  final Value<String> role;
  final Value<bool> suspended;
  final Value<String> scheduleMode;
  final Value<String> unitId;
  final Value<String> unitLabel;
  final Value<String> contractId;
  final Value<String> contractName;
  final Value<String> contractTimezone;
  final Value<int> position;
  final Value<int?> maxPrimaryPerUnit;
  final Value<int?> maxSecondaryPerUnit;
  final Value<int?> maxEmployeePerUnit;
  final Value<int> rowid;
  const MembershipsCompanion({
    this.id = const Value.absent(),
    this.role = const Value.absent(),
    this.suspended = const Value.absent(),
    this.scheduleMode = const Value.absent(),
    this.unitId = const Value.absent(),
    this.unitLabel = const Value.absent(),
    this.contractId = const Value.absent(),
    this.contractName = const Value.absent(),
    this.contractTimezone = const Value.absent(),
    this.position = const Value.absent(),
    this.maxPrimaryPerUnit = const Value.absent(),
    this.maxSecondaryPerUnit = const Value.absent(),
    this.maxEmployeePerUnit = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MembershipsCompanion.insert({
    required String id,
    required String role,
    required bool suspended,
    required String scheduleMode,
    required String unitId,
    required String unitLabel,
    required String contractId,
    required String contractName,
    required String contractTimezone,
    required int position,
    this.maxPrimaryPerUnit = const Value.absent(),
    this.maxSecondaryPerUnit = const Value.absent(),
    this.maxEmployeePerUnit = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       role = Value(role),
       suspended = Value(suspended),
       scheduleMode = Value(scheduleMode),
       unitId = Value(unitId),
       unitLabel = Value(unitLabel),
       contractId = Value(contractId),
       contractName = Value(contractName),
       contractTimezone = Value(contractTimezone),
       position = Value(position);
  static Insertable<Membership> custom({
    Expression<String>? id,
    Expression<String>? role,
    Expression<bool>? suspended,
    Expression<String>? scheduleMode,
    Expression<String>? unitId,
    Expression<String>? unitLabel,
    Expression<String>? contractId,
    Expression<String>? contractName,
    Expression<String>? contractTimezone,
    Expression<int>? position,
    Expression<int>? maxPrimaryPerUnit,
    Expression<int>? maxSecondaryPerUnit,
    Expression<int>? maxEmployeePerUnit,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (role != null) 'role': role,
      if (suspended != null) 'suspended': suspended,
      if (scheduleMode != null) 'schedule_mode': scheduleMode,
      if (unitId != null) 'unit_id': unitId,
      if (unitLabel != null) 'unit_label': unitLabel,
      if (contractId != null) 'contract_id': contractId,
      if (contractName != null) 'contract_name': contractName,
      if (contractTimezone != null) 'contract_timezone': contractTimezone,
      if (position != null) 'position': position,
      if (maxPrimaryPerUnit != null) 'max_primary_per_unit': maxPrimaryPerUnit,
      if (maxSecondaryPerUnit != null)
        'max_secondary_per_unit': maxSecondaryPerUnit,
      if (maxEmployeePerUnit != null)
        'max_employee_per_unit': maxEmployeePerUnit,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MembershipsCompanion copyWith({
    Value<String>? id,
    Value<String>? role,
    Value<bool>? suspended,
    Value<String>? scheduleMode,
    Value<String>? unitId,
    Value<String>? unitLabel,
    Value<String>? contractId,
    Value<String>? contractName,
    Value<String>? contractTimezone,
    Value<int>? position,
    Value<int?>? maxPrimaryPerUnit,
    Value<int?>? maxSecondaryPerUnit,
    Value<int?>? maxEmployeePerUnit,
    Value<int>? rowid,
  }) {
    return MembershipsCompanion(
      id: id ?? this.id,
      role: role ?? this.role,
      suspended: suspended ?? this.suspended,
      scheduleMode: scheduleMode ?? this.scheduleMode,
      unitId: unitId ?? this.unitId,
      unitLabel: unitLabel ?? this.unitLabel,
      contractId: contractId ?? this.contractId,
      contractName: contractName ?? this.contractName,
      contractTimezone: contractTimezone ?? this.contractTimezone,
      position: position ?? this.position,
      maxPrimaryPerUnit: maxPrimaryPerUnit ?? this.maxPrimaryPerUnit,
      maxSecondaryPerUnit: maxSecondaryPerUnit ?? this.maxSecondaryPerUnit,
      maxEmployeePerUnit: maxEmployeePerUnit ?? this.maxEmployeePerUnit,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (suspended.present) {
      map['suspended'] = Variable<bool>(suspended.value);
    }
    if (scheduleMode.present) {
      map['schedule_mode'] = Variable<String>(scheduleMode.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (unitLabel.present) {
      map['unit_label'] = Variable<String>(unitLabel.value);
    }
    if (contractId.present) {
      map['contract_id'] = Variable<String>(contractId.value);
    }
    if (contractName.present) {
      map['contract_name'] = Variable<String>(contractName.value);
    }
    if (contractTimezone.present) {
      map['contract_timezone'] = Variable<String>(contractTimezone.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (maxPrimaryPerUnit.present) {
      map['max_primary_per_unit'] = Variable<int>(maxPrimaryPerUnit.value);
    }
    if (maxSecondaryPerUnit.present) {
      map['max_secondary_per_unit'] = Variable<int>(maxSecondaryPerUnit.value);
    }
    if (maxEmployeePerUnit.present) {
      map['max_employee_per_unit'] = Variable<int>(maxEmployeePerUnit.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MembershipsCompanion(')
          ..write('id: $id, ')
          ..write('role: $role, ')
          ..write('suspended: $suspended, ')
          ..write('scheduleMode: $scheduleMode, ')
          ..write('unitId: $unitId, ')
          ..write('unitLabel: $unitLabel, ')
          ..write('contractId: $contractId, ')
          ..write('contractName: $contractName, ')
          ..write('contractTimezone: $contractTimezone, ')
          ..write('position: $position, ')
          ..write('maxPrimaryPerUnit: $maxPrimaryPerUnit, ')
          ..write('maxSecondaryPerUnit: $maxSecondaryPerUnit, ')
          ..write('maxEmployeePerUnit: $maxEmployeePerUnit, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScheduleWindowsTable extends ScheduleWindows
    with TableInfo<$ScheduleWindowsTable, ScheduleWindow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScheduleWindowsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _membershipIdMeta = const VerificationMeta(
    'membershipId',
  );
  @override
  late final GeneratedColumn<String> membershipId = GeneratedColumn<String>(
    'membership_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES memberships (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dayOfWeekMeta = const VerificationMeta(
    'dayOfWeek',
  );
  @override
  late final GeneratedColumn<String> dayOfWeek = GeneratedColumn<String>(
    'day_of_week',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startTimeMeta = const VerificationMeta(
    'startTime',
  );
  @override
  late final GeneratedColumn<String> startTime = GeneratedColumn<String>(
    'start_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endTimeMeta = const VerificationMeta(
    'endTime',
  );
  @override
  late final GeneratedColumn<String> endTime = GeneratedColumn<String>(
    'end_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    membershipId,
    dayOfWeek,
    startTime,
    endTime,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'schedule_windows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScheduleWindow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('membership_id')) {
      context.handle(
        _membershipIdMeta,
        membershipId.isAcceptableOrUnknown(
          data['membership_id']!,
          _membershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_membershipIdMeta);
    }
    if (data.containsKey('day_of_week')) {
      context.handle(
        _dayOfWeekMeta,
        dayOfWeek.isAcceptableOrUnknown(data['day_of_week']!, _dayOfWeekMeta),
      );
    } else if (isInserting) {
      context.missing(_dayOfWeekMeta);
    }
    if (data.containsKey('start_time')) {
      context.handle(
        _startTimeMeta,
        startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_startTimeMeta);
    }
    if (data.containsKey('end_time')) {
      context.handle(
        _endTimeMeta,
        endTime.isAcceptableOrUnknown(data['end_time']!, _endTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_endTimeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScheduleWindow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScheduleWindow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      membershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}membership_id'],
      )!,
      dayOfWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day_of_week'],
      )!,
      startTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_time'],
      )!,
      endTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_time'],
      )!,
    );
  }

  @override
  $ScheduleWindowsTable createAlias(String alias) {
    return $ScheduleWindowsTable(attachedDatabase, alias);
  }
}

class ScheduleWindow extends DataClass implements Insertable<ScheduleWindow> {
  final int id;
  final String membershipId;
  final String dayOfWeek;
  final String startTime;
  final String endTime;
  const ScheduleWindow({
    required this.id,
    required this.membershipId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['membership_id'] = Variable<String>(membershipId);
    map['day_of_week'] = Variable<String>(dayOfWeek);
    map['start_time'] = Variable<String>(startTime);
    map['end_time'] = Variable<String>(endTime);
    return map;
  }

  ScheduleWindowsCompanion toCompanion(bool nullToAbsent) {
    return ScheduleWindowsCompanion(
      id: Value(id),
      membershipId: Value(membershipId),
      dayOfWeek: Value(dayOfWeek),
      startTime: Value(startTime),
      endTime: Value(endTime),
    );
  }

  factory ScheduleWindow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScheduleWindow(
      id: serializer.fromJson<int>(json['id']),
      membershipId: serializer.fromJson<String>(json['membershipId']),
      dayOfWeek: serializer.fromJson<String>(json['dayOfWeek']),
      startTime: serializer.fromJson<String>(json['startTime']),
      endTime: serializer.fromJson<String>(json['endTime']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'membershipId': serializer.toJson<String>(membershipId),
      'dayOfWeek': serializer.toJson<String>(dayOfWeek),
      'startTime': serializer.toJson<String>(startTime),
      'endTime': serializer.toJson<String>(endTime),
    };
  }

  ScheduleWindow copyWith({
    int? id,
    String? membershipId,
    String? dayOfWeek,
    String? startTime,
    String? endTime,
  }) => ScheduleWindow(
    id: id ?? this.id,
    membershipId: membershipId ?? this.membershipId,
    dayOfWeek: dayOfWeek ?? this.dayOfWeek,
    startTime: startTime ?? this.startTime,
    endTime: endTime ?? this.endTime,
  );
  ScheduleWindow copyWithCompanion(ScheduleWindowsCompanion data) {
    return ScheduleWindow(
      id: data.id.present ? data.id.value : this.id,
      membershipId: data.membershipId.present
          ? data.membershipId.value
          : this.membershipId,
      dayOfWeek: data.dayOfWeek.present ? data.dayOfWeek.value : this.dayOfWeek,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleWindow(')
          ..write('id: $id, ')
          ..write('membershipId: $membershipId, ')
          ..write('dayOfWeek: $dayOfWeek, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, membershipId, dayOfWeek, startTime, endTime);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScheduleWindow &&
          other.id == this.id &&
          other.membershipId == this.membershipId &&
          other.dayOfWeek == this.dayOfWeek &&
          other.startTime == this.startTime &&
          other.endTime == this.endTime);
}

class ScheduleWindowsCompanion extends UpdateCompanion<ScheduleWindow> {
  final Value<int> id;
  final Value<String> membershipId;
  final Value<String> dayOfWeek;
  final Value<String> startTime;
  final Value<String> endTime;
  const ScheduleWindowsCompanion({
    this.id = const Value.absent(),
    this.membershipId = const Value.absent(),
    this.dayOfWeek = const Value.absent(),
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
  });
  ScheduleWindowsCompanion.insert({
    this.id = const Value.absent(),
    required String membershipId,
    required String dayOfWeek,
    required String startTime,
    required String endTime,
  }) : membershipId = Value(membershipId),
       dayOfWeek = Value(dayOfWeek),
       startTime = Value(startTime),
       endTime = Value(endTime);
  static Insertable<ScheduleWindow> custom({
    Expression<int>? id,
    Expression<String>? membershipId,
    Expression<String>? dayOfWeek,
    Expression<String>? startTime,
    Expression<String>? endTime,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (membershipId != null) 'membership_id': membershipId,
      if (dayOfWeek != null) 'day_of_week': dayOfWeek,
      if (startTime != null) 'start_time': startTime,
      if (endTime != null) 'end_time': endTime,
    });
  }

  ScheduleWindowsCompanion copyWith({
    Value<int>? id,
    Value<String>? membershipId,
    Value<String>? dayOfWeek,
    Value<String>? startTime,
    Value<String>? endTime,
  }) {
    return ScheduleWindowsCompanion(
      id: id ?? this.id,
      membershipId: membershipId ?? this.membershipId,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (membershipId.present) {
      map['membership_id'] = Variable<String>(membershipId.value);
    }
    if (dayOfWeek.present) {
      map['day_of_week'] = Variable<String>(dayOfWeek.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<String>(startTime.value);
    }
    if (endTime.present) {
      map['end_time'] = Variable<String>(endTime.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleWindowsCompanion(')
          ..write('id: $id, ')
          ..write('membershipId: $membershipId, ')
          ..write('dayOfWeek: $dayOfWeek, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime')
          ..write(')'))
        .toString();
  }
}

class $GateAccessesTable extends GateAccesses
    with TableInfo<$GateAccessesTable, GateAccessesData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GateAccessesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _membershipIdMeta = const VerificationMeta(
    'membershipId',
  );
  @override
  late final GeneratedColumn<String> membershipId = GeneratedColumn<String>(
    'membership_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES memberships (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _gateIdMeta = const VerificationMeta('gateId');
  @override
  late final GeneratedColumn<String> gateId = GeneratedColumn<String>(
    'gate_id',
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
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _allowedMeta = const VerificationMeta(
    'allowed',
  );
  @override
  late final GeneratedColumn<bool> allowed = GeneratedColumn<bool>(
    'allowed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("allowed" IN (0, 1))',
    ),
  );
  static const VerificationMeta _restrictedAtMeta = const VerificationMeta(
    'restrictedAt',
  );
  @override
  late final GeneratedColumn<String> restrictedAt = GeneratedColumn<String>(
    'restricted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    membershipId,
    gateId,
    name,
    type,
    allowed,
    restrictedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gate_accesses';
  @override
  VerificationContext validateIntegrity(
    Insertable<GateAccessesData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('membership_id')) {
      context.handle(
        _membershipIdMeta,
        membershipId.isAcceptableOrUnknown(
          data['membership_id']!,
          _membershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_membershipIdMeta);
    }
    if (data.containsKey('gate_id')) {
      context.handle(
        _gateIdMeta,
        gateId.isAcceptableOrUnknown(data['gate_id']!, _gateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_gateIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('allowed')) {
      context.handle(
        _allowedMeta,
        allowed.isAcceptableOrUnknown(data['allowed']!, _allowedMeta),
      );
    } else if (isInserting) {
      context.missing(_allowedMeta);
    }
    if (data.containsKey('restricted_at')) {
      context.handle(
        _restrictedAtMeta,
        restrictedAt.isAcceptableOrUnknown(
          data['restricted_at']!,
          _restrictedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {membershipId, gateId};
  @override
  GateAccessesData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GateAccessesData(
      membershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}membership_id'],
      )!,
      gateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gate_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      ),
      allowed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}allowed'],
      )!,
      restrictedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}restricted_at'],
      ),
    );
  }

  @override
  $GateAccessesTable createAlias(String alias) {
    return $GateAccessesTable(attachedDatabase, alias);
  }
}

class GateAccessesData extends DataClass
    implements Insertable<GateAccessesData> {
  final String membershipId;
  final String gateId;
  final String name;

  /// "vehicle" or "pedestrian"; null until the first sync that brings it.
  final String? type;
  final bool allowed;

  /// Widest level that restricts it ("contract", "unit", "membership").
  final String? restrictedAt;
  const GateAccessesData({
    required this.membershipId,
    required this.gateId,
    required this.name,
    this.type,
    required this.allowed,
    this.restrictedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['membership_id'] = Variable<String>(membershipId);
    map['gate_id'] = Variable<String>(gateId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || type != null) {
      map['type'] = Variable<String>(type);
    }
    map['allowed'] = Variable<bool>(allowed);
    if (!nullToAbsent || restrictedAt != null) {
      map['restricted_at'] = Variable<String>(restrictedAt);
    }
    return map;
  }

  GateAccessesCompanion toCompanion(bool nullToAbsent) {
    return GateAccessesCompanion(
      membershipId: Value(membershipId),
      gateId: Value(gateId),
      name: Value(name),
      type: type == null && nullToAbsent ? const Value.absent() : Value(type),
      allowed: Value(allowed),
      restrictedAt: restrictedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(restrictedAt),
    );
  }

  factory GateAccessesData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GateAccessesData(
      membershipId: serializer.fromJson<String>(json['membershipId']),
      gateId: serializer.fromJson<String>(json['gateId']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String?>(json['type']),
      allowed: serializer.fromJson<bool>(json['allowed']),
      restrictedAt: serializer.fromJson<String?>(json['restrictedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'membershipId': serializer.toJson<String>(membershipId),
      'gateId': serializer.toJson<String>(gateId),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String?>(type),
      'allowed': serializer.toJson<bool>(allowed),
      'restrictedAt': serializer.toJson<String?>(restrictedAt),
    };
  }

  GateAccessesData copyWith({
    String? membershipId,
    String? gateId,
    String? name,
    Value<String?> type = const Value.absent(),
    bool? allowed,
    Value<String?> restrictedAt = const Value.absent(),
  }) => GateAccessesData(
    membershipId: membershipId ?? this.membershipId,
    gateId: gateId ?? this.gateId,
    name: name ?? this.name,
    type: type.present ? type.value : this.type,
    allowed: allowed ?? this.allowed,
    restrictedAt: restrictedAt.present ? restrictedAt.value : this.restrictedAt,
  );
  GateAccessesData copyWithCompanion(GateAccessesCompanion data) {
    return GateAccessesData(
      membershipId: data.membershipId.present
          ? data.membershipId.value
          : this.membershipId,
      gateId: data.gateId.present ? data.gateId.value : this.gateId,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      allowed: data.allowed.present ? data.allowed.value : this.allowed,
      restrictedAt: data.restrictedAt.present
          ? data.restrictedAt.value
          : this.restrictedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GateAccessesData(')
          ..write('membershipId: $membershipId, ')
          ..write('gateId: $gateId, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('allowed: $allowed, ')
          ..write('restrictedAt: $restrictedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(membershipId, gateId, name, type, allowed, restrictedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GateAccessesData &&
          other.membershipId == this.membershipId &&
          other.gateId == this.gateId &&
          other.name == this.name &&
          other.type == this.type &&
          other.allowed == this.allowed &&
          other.restrictedAt == this.restrictedAt);
}

class GateAccessesCompanion extends UpdateCompanion<GateAccessesData> {
  final Value<String> membershipId;
  final Value<String> gateId;
  final Value<String> name;
  final Value<String?> type;
  final Value<bool> allowed;
  final Value<String?> restrictedAt;
  final Value<int> rowid;
  const GateAccessesCompanion({
    this.membershipId = const Value.absent(),
    this.gateId = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.allowed = const Value.absent(),
    this.restrictedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GateAccessesCompanion.insert({
    required String membershipId,
    required String gateId,
    required String name,
    this.type = const Value.absent(),
    required bool allowed,
    this.restrictedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : membershipId = Value(membershipId),
       gateId = Value(gateId),
       name = Value(name),
       allowed = Value(allowed);
  static Insertable<GateAccessesData> custom({
    Expression<String>? membershipId,
    Expression<String>? gateId,
    Expression<String>? name,
    Expression<String>? type,
    Expression<bool>? allowed,
    Expression<String>? restrictedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (membershipId != null) 'membership_id': membershipId,
      if (gateId != null) 'gate_id': gateId,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (allowed != null) 'allowed': allowed,
      if (restrictedAt != null) 'restricted_at': restrictedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GateAccessesCompanion copyWith({
    Value<String>? membershipId,
    Value<String>? gateId,
    Value<String>? name,
    Value<String?>? type,
    Value<bool>? allowed,
    Value<String?>? restrictedAt,
    Value<int>? rowid,
  }) {
    return GateAccessesCompanion(
      membershipId: membershipId ?? this.membershipId,
      gateId: gateId ?? this.gateId,
      name: name ?? this.name,
      type: type ?? this.type,
      allowed: allowed ?? this.allowed,
      restrictedAt: restrictedAt ?? this.restrictedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (membershipId.present) {
      map['membership_id'] = Variable<String>(membershipId.value);
    }
    if (gateId.present) {
      map['gate_id'] = Variable<String>(gateId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (allowed.present) {
      map['allowed'] = Variable<bool>(allowed.value);
    }
    if (restrictedAt.present) {
      map['restricted_at'] = Variable<String>(restrictedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GateAccessesCompanion(')
          ..write('membershipId: $membershipId, ')
          ..write('gateId: $gateId, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('allowed: $allowed, ')
          ..write('restrictedAt: $restrictedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ServiceAccessesTable extends ServiceAccesses
    with TableInfo<$ServiceAccessesTable, ServiceAccessesData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServiceAccessesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _membershipIdMeta = const VerificationMeta(
    'membershipId',
  );
  @override
  late final GeneratedColumn<String> membershipId = GeneratedColumn<String>(
    'membership_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES memberships (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _serviceMeta = const VerificationMeta(
    'service',
  );
  @override
  late final GeneratedColumn<String> service = GeneratedColumn<String>(
    'service',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _allowedMeta = const VerificationMeta(
    'allowed',
  );
  @override
  late final GeneratedColumn<bool> allowed = GeneratedColumn<bool>(
    'allowed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("allowed" IN (0, 1))',
    ),
  );
  static const VerificationMeta _restrictedAtMeta = const VerificationMeta(
    'restrictedAt',
  );
  @override
  late final GeneratedColumn<String> restrictedAt = GeneratedColumn<String>(
    'restricted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    membershipId,
    service,
    allowed,
    restrictedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'service_accesses';
  @override
  VerificationContext validateIntegrity(
    Insertable<ServiceAccessesData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('membership_id')) {
      context.handle(
        _membershipIdMeta,
        membershipId.isAcceptableOrUnknown(
          data['membership_id']!,
          _membershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_membershipIdMeta);
    }
    if (data.containsKey('service')) {
      context.handle(
        _serviceMeta,
        service.isAcceptableOrUnknown(data['service']!, _serviceMeta),
      );
    } else if (isInserting) {
      context.missing(_serviceMeta);
    }
    if (data.containsKey('allowed')) {
      context.handle(
        _allowedMeta,
        allowed.isAcceptableOrUnknown(data['allowed']!, _allowedMeta),
      );
    } else if (isInserting) {
      context.missing(_allowedMeta);
    }
    if (data.containsKey('restricted_at')) {
      context.handle(
        _restrictedAtMeta,
        restrictedAt.isAcceptableOrUnknown(
          data['restricted_at']!,
          _restrictedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {membershipId, service};
  @override
  ServiceAccessesData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ServiceAccessesData(
      membershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}membership_id'],
      )!,
      service: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service'],
      )!,
      allowed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}allowed'],
      )!,
      restrictedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}restricted_at'],
      ),
    );
  }

  @override
  $ServiceAccessesTable createAlias(String alias) {
    return $ServiceAccessesTable(attachedDatabase, alias);
  }
}

class ServiceAccessesData extends DataClass
    implements Insertable<ServiceAccessesData> {
  final String membershipId;
  final String service;
  final bool allowed;
  final String? restrictedAt;
  const ServiceAccessesData({
    required this.membershipId,
    required this.service,
    required this.allowed,
    this.restrictedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['membership_id'] = Variable<String>(membershipId);
    map['service'] = Variable<String>(service);
    map['allowed'] = Variable<bool>(allowed);
    if (!nullToAbsent || restrictedAt != null) {
      map['restricted_at'] = Variable<String>(restrictedAt);
    }
    return map;
  }

  ServiceAccessesCompanion toCompanion(bool nullToAbsent) {
    return ServiceAccessesCompanion(
      membershipId: Value(membershipId),
      service: Value(service),
      allowed: Value(allowed),
      restrictedAt: restrictedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(restrictedAt),
    );
  }

  factory ServiceAccessesData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ServiceAccessesData(
      membershipId: serializer.fromJson<String>(json['membershipId']),
      service: serializer.fromJson<String>(json['service']),
      allowed: serializer.fromJson<bool>(json['allowed']),
      restrictedAt: serializer.fromJson<String?>(json['restrictedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'membershipId': serializer.toJson<String>(membershipId),
      'service': serializer.toJson<String>(service),
      'allowed': serializer.toJson<bool>(allowed),
      'restrictedAt': serializer.toJson<String?>(restrictedAt),
    };
  }

  ServiceAccessesData copyWith({
    String? membershipId,
    String? service,
    bool? allowed,
    Value<String?> restrictedAt = const Value.absent(),
  }) => ServiceAccessesData(
    membershipId: membershipId ?? this.membershipId,
    service: service ?? this.service,
    allowed: allowed ?? this.allowed,
    restrictedAt: restrictedAt.present ? restrictedAt.value : this.restrictedAt,
  );
  ServiceAccessesData copyWithCompanion(ServiceAccessesCompanion data) {
    return ServiceAccessesData(
      membershipId: data.membershipId.present
          ? data.membershipId.value
          : this.membershipId,
      service: data.service.present ? data.service.value : this.service,
      allowed: data.allowed.present ? data.allowed.value : this.allowed,
      restrictedAt: data.restrictedAt.present
          ? data.restrictedAt.value
          : this.restrictedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ServiceAccessesData(')
          ..write('membershipId: $membershipId, ')
          ..write('service: $service, ')
          ..write('allowed: $allowed, ')
          ..write('restrictedAt: $restrictedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(membershipId, service, allowed, restrictedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ServiceAccessesData &&
          other.membershipId == this.membershipId &&
          other.service == this.service &&
          other.allowed == this.allowed &&
          other.restrictedAt == this.restrictedAt);
}

class ServiceAccessesCompanion extends UpdateCompanion<ServiceAccessesData> {
  final Value<String> membershipId;
  final Value<String> service;
  final Value<bool> allowed;
  final Value<String?> restrictedAt;
  final Value<int> rowid;
  const ServiceAccessesCompanion({
    this.membershipId = const Value.absent(),
    this.service = const Value.absent(),
    this.allowed = const Value.absent(),
    this.restrictedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ServiceAccessesCompanion.insert({
    required String membershipId,
    required String service,
    required bool allowed,
    this.restrictedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : membershipId = Value(membershipId),
       service = Value(service),
       allowed = Value(allowed);
  static Insertable<ServiceAccessesData> custom({
    Expression<String>? membershipId,
    Expression<String>? service,
    Expression<bool>? allowed,
    Expression<String>? restrictedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (membershipId != null) 'membership_id': membershipId,
      if (service != null) 'service': service,
      if (allowed != null) 'allowed': allowed,
      if (restrictedAt != null) 'restricted_at': restrictedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ServiceAccessesCompanion copyWith({
    Value<String>? membershipId,
    Value<String>? service,
    Value<bool>? allowed,
    Value<String?>? restrictedAt,
    Value<int>? rowid,
  }) {
    return ServiceAccessesCompanion(
      membershipId: membershipId ?? this.membershipId,
      service: service ?? this.service,
      allowed: allowed ?? this.allowed,
      restrictedAt: restrictedAt ?? this.restrictedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (membershipId.present) {
      map['membership_id'] = Variable<String>(membershipId.value);
    }
    if (service.present) {
      map['service'] = Variable<String>(service.value);
    }
    if (allowed.present) {
      map['allowed'] = Variable<bool>(allowed.value);
    }
    if (restrictedAt.present) {
      map['restricted_at'] = Variable<String>(restrictedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServiceAccessesCompanion(')
          ..write('membershipId: $membershipId, ')
          ..write('service: $service, ')
          ..write('allowed: $allowed, ')
          ..write('restrictedAt: $restrictedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ControllersTable extends Controllers
    with TableInfo<$ControllersTable, Controller> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ControllersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractIdMeta = const VerificationMeta(
    'contractId',
  );
  @override
  late final GeneratedColumn<String> contractId = GeneratedColumn<String>(
    'contract_id',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bleNameMeta = const VerificationMeta(
    'bleName',
  );
  @override
  late final GeneratedColumn<String> bleName = GeneratedColumn<String>(
    'ble_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, contractId, name, bleName];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'controllers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Controller> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('contract_id')) {
      context.handle(
        _contractIdMeta,
        contractId.isAcceptableOrUnknown(data['contract_id']!, _contractIdMeta),
      );
    } else if (isInserting) {
      context.missing(_contractIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('ble_name')) {
      context.handle(
        _bleNameMeta,
        bleName.isAcceptableOrUnknown(data['ble_name']!, _bleNameMeta),
      );
    } else if (isInserting) {
      context.missing(_bleNameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Controller map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Controller(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      contractId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contract_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      bleName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ble_name'],
      )!,
    );
  }

  @override
  $ControllersTable createAlias(String alias) {
    return $ControllersTable(attachedDatabase, alias);
  }
}

class Controller extends DataClass implements Insertable<Controller> {
  final String id;
  final String contractId;

  /// As the CMS shows it ("Lobby principal"); null until the first sync of
  /// schema 6.
  final String? name;
  final String bleName;
  const Controller({
    required this.id,
    required this.contractId,
    this.name,
    required this.bleName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['contract_id'] = Variable<String>(contractId);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    map['ble_name'] = Variable<String>(bleName);
    return map;
  }

  ControllersCompanion toCompanion(bool nullToAbsent) {
    return ControllersCompanion(
      id: Value(id),
      contractId: Value(contractId),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      bleName: Value(bleName),
    );
  }

  factory Controller.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Controller(
      id: serializer.fromJson<String>(json['id']),
      contractId: serializer.fromJson<String>(json['contractId']),
      name: serializer.fromJson<String?>(json['name']),
      bleName: serializer.fromJson<String>(json['bleName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'contractId': serializer.toJson<String>(contractId),
      'name': serializer.toJson<String?>(name),
      'bleName': serializer.toJson<String>(bleName),
    };
  }

  Controller copyWith({
    String? id,
    String? contractId,
    Value<String?> name = const Value.absent(),
    String? bleName,
  }) => Controller(
    id: id ?? this.id,
    contractId: contractId ?? this.contractId,
    name: name.present ? name.value : this.name,
    bleName: bleName ?? this.bleName,
  );
  Controller copyWithCompanion(ControllersCompanion data) {
    return Controller(
      id: data.id.present ? data.id.value : this.id,
      contractId: data.contractId.present
          ? data.contractId.value
          : this.contractId,
      name: data.name.present ? data.name.value : this.name,
      bleName: data.bleName.present ? data.bleName.value : this.bleName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Controller(')
          ..write('id: $id, ')
          ..write('contractId: $contractId, ')
          ..write('name: $name, ')
          ..write('bleName: $bleName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, contractId, name, bleName);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Controller &&
          other.id == this.id &&
          other.contractId == this.contractId &&
          other.name == this.name &&
          other.bleName == this.bleName);
}

class ControllersCompanion extends UpdateCompanion<Controller> {
  final Value<String> id;
  final Value<String> contractId;
  final Value<String?> name;
  final Value<String> bleName;
  final Value<int> rowid;
  const ControllersCompanion({
    this.id = const Value.absent(),
    this.contractId = const Value.absent(),
    this.name = const Value.absent(),
    this.bleName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ControllersCompanion.insert({
    required String id,
    required String contractId,
    this.name = const Value.absent(),
    required String bleName,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       contractId = Value(contractId),
       bleName = Value(bleName);
  static Insertable<Controller> custom({
    Expression<String>? id,
    Expression<String>? contractId,
    Expression<String>? name,
    Expression<String>? bleName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contractId != null) 'contract_id': contractId,
      if (name != null) 'name': name,
      if (bleName != null) 'ble_name': bleName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ControllersCompanion copyWith({
    Value<String>? id,
    Value<String>? contractId,
    Value<String?>? name,
    Value<String>? bleName,
    Value<int>? rowid,
  }) {
    return ControllersCompanion(
      id: id ?? this.id,
      contractId: contractId ?? this.contractId,
      name: name ?? this.name,
      bleName: bleName ?? this.bleName,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (contractId.present) {
      map['contract_id'] = Variable<String>(contractId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (bleName.present) {
      map['ble_name'] = Variable<String>(bleName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ControllersCompanion(')
          ..write('id: $id, ')
          ..write('contractId: $contractId, ')
          ..write('name: $name, ')
          ..write('bleName: $bleName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ControllerGatesTable extends ControllerGates
    with TableInfo<$ControllerGatesTable, ControllerGate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ControllerGatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _controllerIdMeta = const VerificationMeta(
    'controllerId',
  );
  @override
  late final GeneratedColumn<String> controllerId = GeneratedColumn<String>(
    'controller_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES controllers (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _gateIdMeta = const VerificationMeta('gateId');
  @override
  late final GeneratedColumn<String> gateId = GeneratedColumn<String>(
    'gate_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [controllerId, gateId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'controller_gates';
  @override
  VerificationContext validateIntegrity(
    Insertable<ControllerGate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('controller_id')) {
      context.handle(
        _controllerIdMeta,
        controllerId.isAcceptableOrUnknown(
          data['controller_id']!,
          _controllerIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_controllerIdMeta);
    }
    if (data.containsKey('gate_id')) {
      context.handle(
        _gateIdMeta,
        gateId.isAcceptableOrUnknown(data['gate_id']!, _gateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_gateIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {controllerId, gateId};
  @override
  ControllerGate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ControllerGate(
      controllerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}controller_id'],
      )!,
      gateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gate_id'],
      )!,
    );
  }

  @override
  $ControllerGatesTable createAlias(String alias) {
    return $ControllerGatesTable(attachedDatabase, alias);
  }
}

class ControllerGate extends DataClass implements Insertable<ControllerGate> {
  final String controllerId;
  final String gateId;
  const ControllerGate({required this.controllerId, required this.gateId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['controller_id'] = Variable<String>(controllerId);
    map['gate_id'] = Variable<String>(gateId);
    return map;
  }

  ControllerGatesCompanion toCompanion(bool nullToAbsent) {
    return ControllerGatesCompanion(
      controllerId: Value(controllerId),
      gateId: Value(gateId),
    );
  }

  factory ControllerGate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ControllerGate(
      controllerId: serializer.fromJson<String>(json['controllerId']),
      gateId: serializer.fromJson<String>(json['gateId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'controllerId': serializer.toJson<String>(controllerId),
      'gateId': serializer.toJson<String>(gateId),
    };
  }

  ControllerGate copyWith({String? controllerId, String? gateId}) =>
      ControllerGate(
        controllerId: controllerId ?? this.controllerId,
        gateId: gateId ?? this.gateId,
      );
  ControllerGate copyWithCompanion(ControllerGatesCompanion data) {
    return ControllerGate(
      controllerId: data.controllerId.present
          ? data.controllerId.value
          : this.controllerId,
      gateId: data.gateId.present ? data.gateId.value : this.gateId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ControllerGate(')
          ..write('controllerId: $controllerId, ')
          ..write('gateId: $gateId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(controllerId, gateId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ControllerGate &&
          other.controllerId == this.controllerId &&
          other.gateId == this.gateId);
}

class ControllerGatesCompanion extends UpdateCompanion<ControllerGate> {
  final Value<String> controllerId;
  final Value<String> gateId;
  final Value<int> rowid;
  const ControllerGatesCompanion({
    this.controllerId = const Value.absent(),
    this.gateId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ControllerGatesCompanion.insert({
    required String controllerId,
    required String gateId,
    this.rowid = const Value.absent(),
  }) : controllerId = Value(controllerId),
       gateId = Value(gateId);
  static Insertable<ControllerGate> custom({
    Expression<String>? controllerId,
    Expression<String>? gateId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (controllerId != null) 'controller_id': controllerId,
      if (gateId != null) 'gate_id': gateId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ControllerGatesCompanion copyWith({
    Value<String>? controllerId,
    Value<String>? gateId,
    Value<int>? rowid,
  }) {
    return ControllerGatesCompanion(
      controllerId: controllerId ?? this.controllerId,
      gateId: gateId ?? this.gateId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (controllerId.present) {
      map['controller_id'] = Variable<String>(controllerId.value);
    }
    if (gateId.present) {
      map['gate_id'] = Variable<String>(gateId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ControllerGatesCompanion(')
          ..write('controllerId: $controllerId, ')
          ..write('gateId: $gateId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncStatesTable extends SyncStates
    with TableInfo<$SyncStatesTable, SyncState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> syncedAt = GeneratedColumn<DateTime>(
    'synced_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _validityDaysMeta = const VerificationMeta(
    'validityDays',
  );
  @override
  late final GeneratedColumn<int> validityDays = GeneratedColumn<int>(
    'validity_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, syncedAt, validityDays];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_syncedAtMeta);
    }
    if (data.containsKey('validity_days')) {
      context.handle(
        _validityDaysMeta,
        validityDays.isAcceptableOrUnknown(
          data['validity_days']!,
          _validityDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_validityDaysMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncState(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at'],
      )!,
      validityDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}validity_days'],
      )!,
    );
  }

  @override
  $SyncStatesTable createAlias(String alias) {
    return $SyncStatesTable(attachedDatabase, alias);
  }
}

class SyncState extends DataClass implements Insertable<SyncState> {
  final int id;
  final DateTime syncedAt;

  /// Bluetooth opens are refused this many days after [syncedAt].
  final int validityDays;
  const SyncState({
    required this.id,
    required this.syncedAt,
    required this.validityDays,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['synced_at'] = Variable<DateTime>(syncedAt);
    map['validity_days'] = Variable<int>(validityDays);
    return map;
  }

  SyncStatesCompanion toCompanion(bool nullToAbsent) {
    return SyncStatesCompanion(
      id: Value(id),
      syncedAt: Value(syncedAt),
      validityDays: Value(validityDays),
    );
  }

  factory SyncState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncState(
      id: serializer.fromJson<int>(json['id']),
      syncedAt: serializer.fromJson<DateTime>(json['syncedAt']),
      validityDays: serializer.fromJson<int>(json['validityDays']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'syncedAt': serializer.toJson<DateTime>(syncedAt),
      'validityDays': serializer.toJson<int>(validityDays),
    };
  }

  SyncState copyWith({int? id, DateTime? syncedAt, int? validityDays}) =>
      SyncState(
        id: id ?? this.id,
        syncedAt: syncedAt ?? this.syncedAt,
        validityDays: validityDays ?? this.validityDays,
      );
  SyncState copyWithCompanion(SyncStatesCompanion data) {
    return SyncState(
      id: data.id.present ? data.id.value : this.id,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
      validityDays: data.validityDays.present
          ? data.validityDays.value
          : this.validityDays,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncState(')
          ..write('id: $id, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('validityDays: $validityDays')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, syncedAt, validityDays);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncState &&
          other.id == this.id &&
          other.syncedAt == this.syncedAt &&
          other.validityDays == this.validityDays);
}

class SyncStatesCompanion extends UpdateCompanion<SyncState> {
  final Value<int> id;
  final Value<DateTime> syncedAt;
  final Value<int> validityDays;
  const SyncStatesCompanion({
    this.id = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.validityDays = const Value.absent(),
  });
  SyncStatesCompanion.insert({
    this.id = const Value.absent(),
    required DateTime syncedAt,
    required int validityDays,
  }) : syncedAt = Value(syncedAt),
       validityDays = Value(validityDays);
  static Insertable<SyncState> custom({
    Expression<int>? id,
    Expression<DateTime>? syncedAt,
    Expression<int>? validityDays,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (validityDays != null) 'validity_days': validityDays,
    });
  }

  SyncStatesCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? syncedAt,
    Value<int>? validityDays,
  }) {
    return SyncStatesCompanion(
      id: id ?? this.id,
      syncedAt: syncedAt ?? this.syncedAt,
      validityDays: validityDays ?? this.validityDays,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<DateTime>(syncedAt.value);
    }
    if (validityDays.present) {
      map['validity_days'] = Variable<int>(validityDays.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStatesCompanion(')
          ..write('id: $id, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('validityDays: $validityDays')
          ..write(')'))
        .toString();
  }
}

class $UsersTable extends Users with TableInfo<$UsersTable, User> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fullNameMeta = const VerificationMeta(
    'fullName',
  );
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
    'full_name',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceNameMeta = const VerificationMeta(
    'deviceName',
  );
  @override
  late final GeneratedColumn<String> deviceName = GeneratedColumn<String>(
    'device_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceBoundAtMeta = const VerificationMeta(
    'deviceBoundAt',
  );
  @override
  late final GeneratedColumn<DateTime> deviceBoundAt =
      GeneratedColumn<DateTime>(
        'device_bound_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fullName,
    phone,
    deviceName,
    deviceBoundAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<User> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('full_name')) {
      context.handle(
        _fullNameMeta,
        fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fullNameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    } else if (isInserting) {
      context.missing(_phoneMeta);
    }
    if (data.containsKey('device_name')) {
      context.handle(
        _deviceNameMeta,
        deviceName.isAcceptableOrUnknown(data['device_name']!, _deviceNameMeta),
      );
    }
    if (data.containsKey('device_bound_at')) {
      context.handle(
        _deviceBoundAtMeta,
        deviceBoundAt.isAcceptableOrUnknown(
          data['device_bound_at']!,
          _deviceBoundAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  User map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return User(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      fullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      )!,
      deviceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_name'],
      ),
      deviceBoundAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}device_bound_at'],
      ),
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class User extends DataClass implements Insertable<User> {
  final String id;
  final String fullName;
  final String phone;

  /// The phone the account is bound to ("Pixel 8"); null when the API
  /// doesn't know its name, or before the first sync of schema 3.
  final String? deviceName;
  final DateTime? deviceBoundAt;
  const User({
    required this.id,
    required this.fullName,
    required this.phone,
    this.deviceName,
    this.deviceBoundAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['full_name'] = Variable<String>(fullName);
    map['phone'] = Variable<String>(phone);
    if (!nullToAbsent || deviceName != null) {
      map['device_name'] = Variable<String>(deviceName);
    }
    if (!nullToAbsent || deviceBoundAt != null) {
      map['device_bound_at'] = Variable<DateTime>(deviceBoundAt);
    }
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      fullName: Value(fullName),
      phone: Value(phone),
      deviceName: deviceName == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceName),
      deviceBoundAt: deviceBoundAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceBoundAt),
    );
  }

  factory User.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return User(
      id: serializer.fromJson<String>(json['id']),
      fullName: serializer.fromJson<String>(json['fullName']),
      phone: serializer.fromJson<String>(json['phone']),
      deviceName: serializer.fromJson<String?>(json['deviceName']),
      deviceBoundAt: serializer.fromJson<DateTime?>(json['deviceBoundAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fullName': serializer.toJson<String>(fullName),
      'phone': serializer.toJson<String>(phone),
      'deviceName': serializer.toJson<String?>(deviceName),
      'deviceBoundAt': serializer.toJson<DateTime?>(deviceBoundAt),
    };
  }

  User copyWith({
    String? id,
    String? fullName,
    String? phone,
    Value<String?> deviceName = const Value.absent(),
    Value<DateTime?> deviceBoundAt = const Value.absent(),
  }) => User(
    id: id ?? this.id,
    fullName: fullName ?? this.fullName,
    phone: phone ?? this.phone,
    deviceName: deviceName.present ? deviceName.value : this.deviceName,
    deviceBoundAt: deviceBoundAt.present
        ? deviceBoundAt.value
        : this.deviceBoundAt,
  );
  User copyWithCompanion(UsersCompanion data) {
    return User(
      id: data.id.present ? data.id.value : this.id,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      phone: data.phone.present ? data.phone.value : this.phone,
      deviceName: data.deviceName.present
          ? data.deviceName.value
          : this.deviceName,
      deviceBoundAt: data.deviceBoundAt.present
          ? data.deviceBoundAt.value
          : this.deviceBoundAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('User(')
          ..write('id: $id, ')
          ..write('fullName: $fullName, ')
          ..write('phone: $phone, ')
          ..write('deviceName: $deviceName, ')
          ..write('deviceBoundAt: $deviceBoundAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, fullName, phone, deviceName, deviceBoundAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is User &&
          other.id == this.id &&
          other.fullName == this.fullName &&
          other.phone == this.phone &&
          other.deviceName == this.deviceName &&
          other.deviceBoundAt == this.deviceBoundAt);
}

class UsersCompanion extends UpdateCompanion<User> {
  final Value<String> id;
  final Value<String> fullName;
  final Value<String> phone;
  final Value<String?> deviceName;
  final Value<DateTime?> deviceBoundAt;
  final Value<int> rowid;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.fullName = const Value.absent(),
    this.phone = const Value.absent(),
    this.deviceName = const Value.absent(),
    this.deviceBoundAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsersCompanion.insert({
    required String id,
    required String fullName,
    required String phone,
    this.deviceName = const Value.absent(),
    this.deviceBoundAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fullName = Value(fullName),
       phone = Value(phone);
  static Insertable<User> custom({
    Expression<String>? id,
    Expression<String>? fullName,
    Expression<String>? phone,
    Expression<String>? deviceName,
    Expression<DateTime>? deviceBoundAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fullName != null) 'full_name': fullName,
      if (phone != null) 'phone': phone,
      if (deviceName != null) 'device_name': deviceName,
      if (deviceBoundAt != null) 'device_bound_at': deviceBoundAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsersCompanion copyWith({
    Value<String>? id,
    Value<String>? fullName,
    Value<String>? phone,
    Value<String?>? deviceName,
    Value<DateTime?>? deviceBoundAt,
    Value<int>? rowid,
  }) {
    return UsersCompanion(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      deviceName: deviceName ?? this.deviceName,
      deviceBoundAt: deviceBoundAt ?? this.deviceBoundAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (deviceName.present) {
      map['device_name'] = Variable<String>(deviceName.value);
    }
    if (deviceBoundAt.present) {
      map['device_bound_at'] = Variable<DateTime>(deviceBoundAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('fullName: $fullName, ')
          ..write('phone: $phone, ')
          ..write('deviceName: $deviceName, ')
          ..write('deviceBoundAt: $deviceBoundAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PreferencesTable extends Preferences
    with TableInfo<$PreferencesTable, Preference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PreferencesTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<Preference> instance, {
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
  Preference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Preference(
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
  $PreferencesTable createAlias(String alias) {
    return $PreferencesTable(attachedDatabase, alias);
  }
}

class Preference extends DataClass implements Insertable<Preference> {
  final String key;
  final String value;
  const Preference({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  PreferencesCompanion toCompanion(bool nullToAbsent) {
    return PreferencesCompanion(key: Value(key), value: Value(value));
  }

  factory Preference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Preference(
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

  Preference copyWith({String? key, String? value}) =>
      Preference(key: key ?? this.key, value: value ?? this.value);
  Preference copyWithCompanion(PreferencesCompanion data) {
    return Preference(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Preference(')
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
      (other is Preference &&
          other.key == this.key &&
          other.value == this.value);
}

class PreferencesCompanion extends UpdateCompanion<Preference> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const PreferencesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PreferencesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Preference> custom({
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

  PreferencesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return PreferencesCompanion(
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
    return (StringBuffer('PreferencesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DeviceSettingsTable extends DeviceSettings
    with TableInfo<$DeviceSettingsTable, DeviceSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeviceSettingsTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'device_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeviceSetting> instance, {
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
  DeviceSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeviceSetting(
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
  $DeviceSettingsTable createAlias(String alias) {
    return $DeviceSettingsTable(attachedDatabase, alias);
  }
}

class DeviceSetting extends DataClass implements Insertable<DeviceSetting> {
  final String key;
  final String value;
  const DeviceSetting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  DeviceSettingsCompanion toCompanion(bool nullToAbsent) {
    return DeviceSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory DeviceSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeviceSetting(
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

  DeviceSetting copyWith({String? key, String? value}) =>
      DeviceSetting(key: key ?? this.key, value: value ?? this.value);
  DeviceSetting copyWithCompanion(DeviceSettingsCompanion data) {
    return DeviceSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeviceSetting(')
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
      (other is DeviceSetting &&
          other.key == this.key &&
          other.value == this.value);
}

class DeviceSettingsCompanion extends UpdateCompanion<DeviceSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const DeviceSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeviceSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<DeviceSetting> custom({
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

  DeviceSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return DeviceSettingsCompanion(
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
    return (StringBuffer('DeviceSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingEventsTable extends PendingEvents
    with TableInfo<$PendingEventsTable, PendingEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingEventsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _gateIdMeta = const VerificationMeta('gateId');
  @override
  late final GeneratedColumn<String> gateId = GeneratedColumn<String>(
    'gate_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _membershipIdMeta = const VerificationMeta(
    'membershipId',
  );
  @override
  late final GeneratedColumn<String> membershipId = GeneratedColumn<String>(
    'membership_id',
    aliasedName,
    false,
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resultMeta = const VerificationMeta('result');
  @override
  late final GeneratedColumn<String> result = GeneratedColumn<String>(
    'result',
    aliasedName,
    false,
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
  static const VerificationMeta _occurredAtMsMeta = const VerificationMeta(
    'occurredAtMs',
  );
  @override
  late final GeneratedColumn<int> occurredAtMs = GeneratedColumn<int>(
    'occurred_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userFullNameMeta = const VerificationMeta(
    'userFullName',
  );
  @override
  late final GeneratedColumn<String> userFullName = GeneratedColumn<String>(
    'user_full_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userPhoneMeta = const VerificationMeta(
    'userPhone',
  );
  @override
  late final GeneratedColumn<String> userPhone = GeneratedColumn<String>(
    'user_phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitLabelMeta = const VerificationMeta(
    'unitLabel',
  );
  @override
  late final GeneratedColumn<String> unitLabel = GeneratedColumn<String>(
    'unit_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractNameMeta = const VerificationMeta(
    'contractName',
  );
  @override
  late final GeneratedColumn<String> contractName = GeneratedColumn<String>(
    'contract_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gateNameMeta = const VerificationMeta(
    'gateName',
  );
  @override
  late final GeneratedColumn<String> gateName = GeneratedColumn<String>(
    'gate_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    gateId,
    membershipId,
    direction,
    result,
    reason,
    occurredAtMs,
    userFullName,
    userPhone,
    unitLabel,
    contractName,
    gateName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingEvent> instance, {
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
    if (data.containsKey('gate_id')) {
      context.handle(
        _gateIdMeta,
        gateId.isAcceptableOrUnknown(data['gate_id']!, _gateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_gateIdMeta);
    }
    if (data.containsKey('membership_id')) {
      context.handle(
        _membershipIdMeta,
        membershipId.isAcceptableOrUnknown(
          data['membership_id']!,
          _membershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_membershipIdMeta);
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('result')) {
      context.handle(
        _resultMeta,
        result.isAcceptableOrUnknown(data['result']!, _resultMeta),
      );
    } else if (isInserting) {
      context.missing(_resultMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('occurred_at_ms')) {
      context.handle(
        _occurredAtMsMeta,
        occurredAtMs.isAcceptableOrUnknown(
          data['occurred_at_ms']!,
          _occurredAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMsMeta);
    }
    if (data.containsKey('user_full_name')) {
      context.handle(
        _userFullNameMeta,
        userFullName.isAcceptableOrUnknown(
          data['user_full_name']!,
          _userFullNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_userFullNameMeta);
    }
    if (data.containsKey('user_phone')) {
      context.handle(
        _userPhoneMeta,
        userPhone.isAcceptableOrUnknown(data['user_phone']!, _userPhoneMeta),
      );
    } else if (isInserting) {
      context.missing(_userPhoneMeta);
    }
    if (data.containsKey('unit_label')) {
      context.handle(
        _unitLabelMeta,
        unitLabel.isAcceptableOrUnknown(data['unit_label']!, _unitLabelMeta),
      );
    } else if (isInserting) {
      context.missing(_unitLabelMeta);
    }
    if (data.containsKey('contract_name')) {
      context.handle(
        _contractNameMeta,
        contractName.isAcceptableOrUnknown(
          data['contract_name']!,
          _contractNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contractNameMeta);
    }
    if (data.containsKey('gate_name')) {
      context.handle(
        _gateNameMeta,
        gateName.isAcceptableOrUnknown(data['gate_name']!, _gateNameMeta),
      );
    } else if (isInserting) {
      context.missing(_gateNameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendingEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      gateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gate_id'],
      )!,
      membershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}membership_id'],
      )!,
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      result: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      occurredAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at_ms'],
      )!,
      userFullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_full_name'],
      )!,
      userPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_phone'],
      )!,
      unitLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_label'],
      )!,
      contractName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contract_name'],
      )!,
      gateName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gate_name'],
      )!,
    );
  }

  @override
  $PendingEventsTable createAlias(String alias) {
    return $PendingEventsTable(attachedDatabase, alias);
  }
}

class PendingEvent extends DataClass implements Insertable<PendingEvent> {
  /// The event's id, made on the phone (the command's `eventId`).
  final String id;
  final String userId;
  final String gateId;
  final String membershipId;

  /// "entry" or "exit".
  final String direction;

  /// "granted", "denied" or "failed".
  final String result;

  /// The API's reason; null when granted.
  final String? reason;

  /// UTC milliseconds: the same instant the controller was sent (a
  /// `dateTime()` column keeps only seconds).
  final int occurredAtMs;
  final String userFullName;
  final String userPhone;
  final String unitLabel;
  final String contractName;
  final String gateName;
  const PendingEvent({
    required this.id,
    required this.userId,
    required this.gateId,
    required this.membershipId,
    required this.direction,
    required this.result,
    this.reason,
    required this.occurredAtMs,
    required this.userFullName,
    required this.userPhone,
    required this.unitLabel,
    required this.contractName,
    required this.gateName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['gate_id'] = Variable<String>(gateId);
    map['membership_id'] = Variable<String>(membershipId);
    map['direction'] = Variable<String>(direction);
    map['result'] = Variable<String>(result);
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    map['occurred_at_ms'] = Variable<int>(occurredAtMs);
    map['user_full_name'] = Variable<String>(userFullName);
    map['user_phone'] = Variable<String>(userPhone);
    map['unit_label'] = Variable<String>(unitLabel);
    map['contract_name'] = Variable<String>(contractName);
    map['gate_name'] = Variable<String>(gateName);
    return map;
  }

  PendingEventsCompanion toCompanion(bool nullToAbsent) {
    return PendingEventsCompanion(
      id: Value(id),
      userId: Value(userId),
      gateId: Value(gateId),
      membershipId: Value(membershipId),
      direction: Value(direction),
      result: Value(result),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      occurredAtMs: Value(occurredAtMs),
      userFullName: Value(userFullName),
      userPhone: Value(userPhone),
      unitLabel: Value(unitLabel),
      contractName: Value(contractName),
      gateName: Value(gateName),
    );
  }

  factory PendingEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingEvent(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      gateId: serializer.fromJson<String>(json['gateId']),
      membershipId: serializer.fromJson<String>(json['membershipId']),
      direction: serializer.fromJson<String>(json['direction']),
      result: serializer.fromJson<String>(json['result']),
      reason: serializer.fromJson<String?>(json['reason']),
      occurredAtMs: serializer.fromJson<int>(json['occurredAtMs']),
      userFullName: serializer.fromJson<String>(json['userFullName']),
      userPhone: serializer.fromJson<String>(json['userPhone']),
      unitLabel: serializer.fromJson<String>(json['unitLabel']),
      contractName: serializer.fromJson<String>(json['contractName']),
      gateName: serializer.fromJson<String>(json['gateName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'gateId': serializer.toJson<String>(gateId),
      'membershipId': serializer.toJson<String>(membershipId),
      'direction': serializer.toJson<String>(direction),
      'result': serializer.toJson<String>(result),
      'reason': serializer.toJson<String?>(reason),
      'occurredAtMs': serializer.toJson<int>(occurredAtMs),
      'userFullName': serializer.toJson<String>(userFullName),
      'userPhone': serializer.toJson<String>(userPhone),
      'unitLabel': serializer.toJson<String>(unitLabel),
      'contractName': serializer.toJson<String>(contractName),
      'gateName': serializer.toJson<String>(gateName),
    };
  }

  PendingEvent copyWith({
    String? id,
    String? userId,
    String? gateId,
    String? membershipId,
    String? direction,
    String? result,
    Value<String?> reason = const Value.absent(),
    int? occurredAtMs,
    String? userFullName,
    String? userPhone,
    String? unitLabel,
    String? contractName,
    String? gateName,
  }) => PendingEvent(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    gateId: gateId ?? this.gateId,
    membershipId: membershipId ?? this.membershipId,
    direction: direction ?? this.direction,
    result: result ?? this.result,
    reason: reason.present ? reason.value : this.reason,
    occurredAtMs: occurredAtMs ?? this.occurredAtMs,
    userFullName: userFullName ?? this.userFullName,
    userPhone: userPhone ?? this.userPhone,
    unitLabel: unitLabel ?? this.unitLabel,
    contractName: contractName ?? this.contractName,
    gateName: gateName ?? this.gateName,
  );
  PendingEvent copyWithCompanion(PendingEventsCompanion data) {
    return PendingEvent(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      gateId: data.gateId.present ? data.gateId.value : this.gateId,
      membershipId: data.membershipId.present
          ? data.membershipId.value
          : this.membershipId,
      direction: data.direction.present ? data.direction.value : this.direction,
      result: data.result.present ? data.result.value : this.result,
      reason: data.reason.present ? data.reason.value : this.reason,
      occurredAtMs: data.occurredAtMs.present
          ? data.occurredAtMs.value
          : this.occurredAtMs,
      userFullName: data.userFullName.present
          ? data.userFullName.value
          : this.userFullName,
      userPhone: data.userPhone.present ? data.userPhone.value : this.userPhone,
      unitLabel: data.unitLabel.present ? data.unitLabel.value : this.unitLabel,
      contractName: data.contractName.present
          ? data.contractName.value
          : this.contractName,
      gateName: data.gateName.present ? data.gateName.value : this.gateName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingEvent(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('gateId: $gateId, ')
          ..write('membershipId: $membershipId, ')
          ..write('direction: $direction, ')
          ..write('result: $result, ')
          ..write('reason: $reason, ')
          ..write('occurredAtMs: $occurredAtMs, ')
          ..write('userFullName: $userFullName, ')
          ..write('userPhone: $userPhone, ')
          ..write('unitLabel: $unitLabel, ')
          ..write('contractName: $contractName, ')
          ..write('gateName: $gateName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    gateId,
    membershipId,
    direction,
    result,
    reason,
    occurredAtMs,
    userFullName,
    userPhone,
    unitLabel,
    contractName,
    gateName,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingEvent &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.gateId == this.gateId &&
          other.membershipId == this.membershipId &&
          other.direction == this.direction &&
          other.result == this.result &&
          other.reason == this.reason &&
          other.occurredAtMs == this.occurredAtMs &&
          other.userFullName == this.userFullName &&
          other.userPhone == this.userPhone &&
          other.unitLabel == this.unitLabel &&
          other.contractName == this.contractName &&
          other.gateName == this.gateName);
}

class PendingEventsCompanion extends UpdateCompanion<PendingEvent> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> gateId;
  final Value<String> membershipId;
  final Value<String> direction;
  final Value<String> result;
  final Value<String?> reason;
  final Value<int> occurredAtMs;
  final Value<String> userFullName;
  final Value<String> userPhone;
  final Value<String> unitLabel;
  final Value<String> contractName;
  final Value<String> gateName;
  final Value<int> rowid;
  const PendingEventsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.gateId = const Value.absent(),
    this.membershipId = const Value.absent(),
    this.direction = const Value.absent(),
    this.result = const Value.absent(),
    this.reason = const Value.absent(),
    this.occurredAtMs = const Value.absent(),
    this.userFullName = const Value.absent(),
    this.userPhone = const Value.absent(),
    this.unitLabel = const Value.absent(),
    this.contractName = const Value.absent(),
    this.gateName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingEventsCompanion.insert({
    required String id,
    required String userId,
    required String gateId,
    required String membershipId,
    required String direction,
    required String result,
    this.reason = const Value.absent(),
    required int occurredAtMs,
    required String userFullName,
    required String userPhone,
    required String unitLabel,
    required String contractName,
    required String gateName,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       gateId = Value(gateId),
       membershipId = Value(membershipId),
       direction = Value(direction),
       result = Value(result),
       occurredAtMs = Value(occurredAtMs),
       userFullName = Value(userFullName),
       userPhone = Value(userPhone),
       unitLabel = Value(unitLabel),
       contractName = Value(contractName),
       gateName = Value(gateName);
  static Insertable<PendingEvent> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? gateId,
    Expression<String>? membershipId,
    Expression<String>? direction,
    Expression<String>? result,
    Expression<String>? reason,
    Expression<int>? occurredAtMs,
    Expression<String>? userFullName,
    Expression<String>? userPhone,
    Expression<String>? unitLabel,
    Expression<String>? contractName,
    Expression<String>? gateName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (gateId != null) 'gate_id': gateId,
      if (membershipId != null) 'membership_id': membershipId,
      if (direction != null) 'direction': direction,
      if (result != null) 'result': result,
      if (reason != null) 'reason': reason,
      if (occurredAtMs != null) 'occurred_at_ms': occurredAtMs,
      if (userFullName != null) 'user_full_name': userFullName,
      if (userPhone != null) 'user_phone': userPhone,
      if (unitLabel != null) 'unit_label': unitLabel,
      if (contractName != null) 'contract_name': contractName,
      if (gateName != null) 'gate_name': gateName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? gateId,
    Value<String>? membershipId,
    Value<String>? direction,
    Value<String>? result,
    Value<String?>? reason,
    Value<int>? occurredAtMs,
    Value<String>? userFullName,
    Value<String>? userPhone,
    Value<String>? unitLabel,
    Value<String>? contractName,
    Value<String>? gateName,
    Value<int>? rowid,
  }) {
    return PendingEventsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      gateId: gateId ?? this.gateId,
      membershipId: membershipId ?? this.membershipId,
      direction: direction ?? this.direction,
      result: result ?? this.result,
      reason: reason ?? this.reason,
      occurredAtMs: occurredAtMs ?? this.occurredAtMs,
      userFullName: userFullName ?? this.userFullName,
      userPhone: userPhone ?? this.userPhone,
      unitLabel: unitLabel ?? this.unitLabel,
      contractName: contractName ?? this.contractName,
      gateName: gateName ?? this.gateName,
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
    if (gateId.present) {
      map['gate_id'] = Variable<String>(gateId.value);
    }
    if (membershipId.present) {
      map['membership_id'] = Variable<String>(membershipId.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (result.present) {
      map['result'] = Variable<String>(result.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (occurredAtMs.present) {
      map['occurred_at_ms'] = Variable<int>(occurredAtMs.value);
    }
    if (userFullName.present) {
      map['user_full_name'] = Variable<String>(userFullName.value);
    }
    if (userPhone.present) {
      map['user_phone'] = Variable<String>(userPhone.value);
    }
    if (unitLabel.present) {
      map['unit_label'] = Variable<String>(unitLabel.value);
    }
    if (contractName.present) {
      map['contract_name'] = Variable<String>(contractName.value);
    }
    if (gateName.present) {
      map['gate_name'] = Variable<String>(gateName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingEventsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('gateId: $gateId, ')
          ..write('membershipId: $membershipId, ')
          ..write('direction: $direction, ')
          ..write('result: $result, ')
          ..write('reason: $reason, ')
          ..write('occurredAtMs: $occurredAtMs, ')
          ..write('userFullName: $userFullName, ')
          ..write('userPhone: $userPhone, ')
          ..write('unitLabel: $unitLabel, ')
          ..write('contractName: $contractName, ')
          ..write('gateName: $gateName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $MembershipsTable memberships = $MembershipsTable(this);
  late final $ScheduleWindowsTable scheduleWindows = $ScheduleWindowsTable(
    this,
  );
  late final $GateAccessesTable gateAccesses = $GateAccessesTable(this);
  late final $ServiceAccessesTable serviceAccesses = $ServiceAccessesTable(
    this,
  );
  late final $ControllersTable controllers = $ControllersTable(this);
  late final $ControllerGatesTable controllerGates = $ControllerGatesTable(
    this,
  );
  late final $SyncStatesTable syncStates = $SyncStatesTable(this);
  late final $UsersTable users = $UsersTable(this);
  late final $PreferencesTable preferences = $PreferencesTable(this);
  late final $DeviceSettingsTable deviceSettings = $DeviceSettingsTable(this);
  late final $PendingEventsTable pendingEvents = $PendingEventsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    memberships,
    scheduleWindows,
    gateAccesses,
    serviceAccesses,
    controllers,
    controllerGates,
    syncStates,
    users,
    preferences,
    deviceSettings,
    pendingEvents,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'memberships',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('schedule_windows', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'memberships',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('gate_accesses', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'memberships',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('service_accesses', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'controllers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('controller_gates', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$MembershipsTableCreateCompanionBuilder =
    MembershipsCompanion Function({
      required String id,
      required String role,
      required bool suspended,
      required String scheduleMode,
      required String unitId,
      required String unitLabel,
      required String contractId,
      required String contractName,
      required String contractTimezone,
      required int position,
      Value<int?> maxPrimaryPerUnit,
      Value<int?> maxSecondaryPerUnit,
      Value<int?> maxEmployeePerUnit,
      Value<int> rowid,
    });
typedef $$MembershipsTableUpdateCompanionBuilder =
    MembershipsCompanion Function({
      Value<String> id,
      Value<String> role,
      Value<bool> suspended,
      Value<String> scheduleMode,
      Value<String> unitId,
      Value<String> unitLabel,
      Value<String> contractId,
      Value<String> contractName,
      Value<String> contractTimezone,
      Value<int> position,
      Value<int?> maxPrimaryPerUnit,
      Value<int?> maxSecondaryPerUnit,
      Value<int?> maxEmployeePerUnit,
      Value<int> rowid,
    });

final class $$MembershipsTableReferences
    extends BaseReferences<_$AppDatabase, $MembershipsTable, Membership> {
  $$MembershipsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ScheduleWindowsTable, List<ScheduleWindow>>
  _scheduleWindowsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.scheduleWindows,
    aliasName: 'memberships__id__schedule_windows__membership_id',
  );

  $$ScheduleWindowsTableProcessedTableManager get scheduleWindowsRefs {
    final manager = $$ScheduleWindowsTableTableManager(
      $_db,
      $_db.scheduleWindows,
    ).filter((f) => f.membershipId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _scheduleWindowsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GateAccessesTable, List<GateAccessesData>>
  _gateAccessesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.gateAccesses,
    aliasName: 'memberships__id__gate_accesses__membership_id',
  );

  $$GateAccessesTableProcessedTableManager get gateAccessesRefs {
    final manager = $$GateAccessesTableTableManager(
      $_db,
      $_db.gateAccesses,
    ).filter((f) => f.membershipId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_gateAccessesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ServiceAccessesTable, List<ServiceAccessesData>>
  _serviceAccessesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.serviceAccesses,
    aliasName: 'memberships__id__service_accesses__membership_id',
  );

  $$ServiceAccessesTableProcessedTableManager get serviceAccessesRefs {
    final manager = $$ServiceAccessesTableTableManager(
      $_db,
      $_db.serviceAccesses,
    ).filter((f) => f.membershipId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _serviceAccessesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MembershipsTableFilterComposer
    extends Composer<_$AppDatabase, $MembershipsTable> {
  $$MembershipsTableFilterComposer({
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

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get suspended => $composableBuilder(
    column: $table.suspended,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scheduleMode => $composableBuilder(
    column: $table.scheduleMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitLabel => $composableBuilder(
    column: $table.unitLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contractId => $composableBuilder(
    column: $table.contractId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contractName => $composableBuilder(
    column: $table.contractName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contractTimezone => $composableBuilder(
    column: $table.contractTimezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxPrimaryPerUnit => $composableBuilder(
    column: $table.maxPrimaryPerUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxSecondaryPerUnit => $composableBuilder(
    column: $table.maxSecondaryPerUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxEmployeePerUnit => $composableBuilder(
    column: $table.maxEmployeePerUnit,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> scheduleWindowsRefs(
    Expression<bool> Function($$ScheduleWindowsTableFilterComposer f) f,
  ) {
    final $$ScheduleWindowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.scheduleWindows,
      getReferencedColumn: (t) => t.membershipId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScheduleWindowsTableFilterComposer(
            $db: $db,
            $table: $db.scheduleWindows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> gateAccessesRefs(
    Expression<bool> Function($$GateAccessesTableFilterComposer f) f,
  ) {
    final $$GateAccessesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gateAccesses,
      getReferencedColumn: (t) => t.membershipId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GateAccessesTableFilterComposer(
            $db: $db,
            $table: $db.gateAccesses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> serviceAccessesRefs(
    Expression<bool> Function($$ServiceAccessesTableFilterComposer f) f,
  ) {
    final $$ServiceAccessesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.serviceAccesses,
      getReferencedColumn: (t) => t.membershipId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServiceAccessesTableFilterComposer(
            $db: $db,
            $table: $db.serviceAccesses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MembershipsTableOrderingComposer
    extends Composer<_$AppDatabase, $MembershipsTable> {
  $$MembershipsTableOrderingComposer({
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

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get suspended => $composableBuilder(
    column: $table.suspended,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduleMode => $composableBuilder(
    column: $table.scheduleMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitLabel => $composableBuilder(
    column: $table.unitLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contractId => $composableBuilder(
    column: $table.contractId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contractName => $composableBuilder(
    column: $table.contractName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contractTimezone => $composableBuilder(
    column: $table.contractTimezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxPrimaryPerUnit => $composableBuilder(
    column: $table.maxPrimaryPerUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxSecondaryPerUnit => $composableBuilder(
    column: $table.maxSecondaryPerUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxEmployeePerUnit => $composableBuilder(
    column: $table.maxEmployeePerUnit,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MembershipsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MembershipsTable> {
  $$MembershipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<bool> get suspended =>
      $composableBuilder(column: $table.suspended, builder: (column) => column);

  GeneratedColumn<String> get scheduleMode => $composableBuilder(
    column: $table.scheduleMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<String> get unitLabel =>
      $composableBuilder(column: $table.unitLabel, builder: (column) => column);

  GeneratedColumn<String> get contractId => $composableBuilder(
    column: $table.contractId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contractName => $composableBuilder(
    column: $table.contractName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contractTimezone => $composableBuilder(
    column: $table.contractTimezone,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get maxPrimaryPerUnit => $composableBuilder(
    column: $table.maxPrimaryPerUnit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxSecondaryPerUnit => $composableBuilder(
    column: $table.maxSecondaryPerUnit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxEmployeePerUnit => $composableBuilder(
    column: $table.maxEmployeePerUnit,
    builder: (column) => column,
  );

  Expression<T> scheduleWindowsRefs<T extends Object>(
    Expression<T> Function($$ScheduleWindowsTableAnnotationComposer a) f,
  ) {
    final $$ScheduleWindowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.scheduleWindows,
      getReferencedColumn: (t) => t.membershipId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScheduleWindowsTableAnnotationComposer(
            $db: $db,
            $table: $db.scheduleWindows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> gateAccessesRefs<T extends Object>(
    Expression<T> Function($$GateAccessesTableAnnotationComposer a) f,
  ) {
    final $$GateAccessesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gateAccesses,
      getReferencedColumn: (t) => t.membershipId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GateAccessesTableAnnotationComposer(
            $db: $db,
            $table: $db.gateAccesses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> serviceAccessesRefs<T extends Object>(
    Expression<T> Function($$ServiceAccessesTableAnnotationComposer a) f,
  ) {
    final $$ServiceAccessesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.serviceAccesses,
      getReferencedColumn: (t) => t.membershipId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServiceAccessesTableAnnotationComposer(
            $db: $db,
            $table: $db.serviceAccesses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MembershipsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MembershipsTable,
          Membership,
          $$MembershipsTableFilterComposer,
          $$MembershipsTableOrderingComposer,
          $$MembershipsTableAnnotationComposer,
          $$MembershipsTableCreateCompanionBuilder,
          $$MembershipsTableUpdateCompanionBuilder,
          (Membership, $$MembershipsTableReferences),
          Membership,
          PrefetchHooks Function({
            bool scheduleWindowsRefs,
            bool gateAccessesRefs,
            bool serviceAccessesRefs,
          })
        > {
  $$MembershipsTableTableManager(_$AppDatabase db, $MembershipsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MembershipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MembershipsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MembershipsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<bool> suspended = const Value.absent(),
                Value<String> scheduleMode = const Value.absent(),
                Value<String> unitId = const Value.absent(),
                Value<String> unitLabel = const Value.absent(),
                Value<String> contractId = const Value.absent(),
                Value<String> contractName = const Value.absent(),
                Value<String> contractTimezone = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int?> maxPrimaryPerUnit = const Value.absent(),
                Value<int?> maxSecondaryPerUnit = const Value.absent(),
                Value<int?> maxEmployeePerUnit = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MembershipsCompanion(
                id: id,
                role: role,
                suspended: suspended,
                scheduleMode: scheduleMode,
                unitId: unitId,
                unitLabel: unitLabel,
                contractId: contractId,
                contractName: contractName,
                contractTimezone: contractTimezone,
                position: position,
                maxPrimaryPerUnit: maxPrimaryPerUnit,
                maxSecondaryPerUnit: maxSecondaryPerUnit,
                maxEmployeePerUnit: maxEmployeePerUnit,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String role,
                required bool suspended,
                required String scheduleMode,
                required String unitId,
                required String unitLabel,
                required String contractId,
                required String contractName,
                required String contractTimezone,
                required int position,
                Value<int?> maxPrimaryPerUnit = const Value.absent(),
                Value<int?> maxSecondaryPerUnit = const Value.absent(),
                Value<int?> maxEmployeePerUnit = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MembershipsCompanion.insert(
                id: id,
                role: role,
                suspended: suspended,
                scheduleMode: scheduleMode,
                unitId: unitId,
                unitLabel: unitLabel,
                contractId: contractId,
                contractName: contractName,
                contractTimezone: contractTimezone,
                position: position,
                maxPrimaryPerUnit: maxPrimaryPerUnit,
                maxSecondaryPerUnit: maxSecondaryPerUnit,
                maxEmployeePerUnit: maxEmployeePerUnit,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MembershipsTable, Membership>(table),
                  $$MembershipsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                scheduleWindowsRefs = false,
                gateAccessesRefs = false,
                serviceAccessesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (scheduleWindowsRefs) db.scheduleWindows,
                    if (gateAccessesRefs) db.gateAccesses,
                    if (serviceAccessesRefs) db.serviceAccesses,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (scheduleWindowsRefs)
                        await $_getPrefetchedData<
                          Membership,
                          $MembershipsTable,
                          ScheduleWindow
                        >(
                          currentTable: table,
                          referencedTable: $$MembershipsTableReferences
                              ._scheduleWindowsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MembershipsTableReferences(
                                db,
                                table,
                                p0,
                              ).scheduleWindowsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.membershipId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (gateAccessesRefs)
                        await $_getPrefetchedData<
                          Membership,
                          $MembershipsTable,
                          GateAccessesData
                        >(
                          currentTable: table,
                          referencedTable: $$MembershipsTableReferences
                              ._gateAccessesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MembershipsTableReferences(
                                db,
                                table,
                                p0,
                              ).gateAccessesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.membershipId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (serviceAccessesRefs)
                        await $_getPrefetchedData<
                          Membership,
                          $MembershipsTable,
                          ServiceAccessesData
                        >(
                          currentTable: table,
                          referencedTable: $$MembershipsTableReferences
                              ._serviceAccessesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MembershipsTableReferences(
                                db,
                                table,
                                p0,
                              ).serviceAccessesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.membershipId == item.id,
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

typedef $$MembershipsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MembershipsTable,
      Membership,
      $$MembershipsTableFilterComposer,
      $$MembershipsTableOrderingComposer,
      $$MembershipsTableAnnotationComposer,
      $$MembershipsTableCreateCompanionBuilder,
      $$MembershipsTableUpdateCompanionBuilder,
      (Membership, $$MembershipsTableReferences),
      Membership,
      PrefetchHooks Function({
        bool scheduleWindowsRefs,
        bool gateAccessesRefs,
        bool serviceAccessesRefs,
      })
    >;
typedef $$ScheduleWindowsTableCreateCompanionBuilder =
    ScheduleWindowsCompanion Function({
      Value<int> id,
      required String membershipId,
      required String dayOfWeek,
      required String startTime,
      required String endTime,
    });
typedef $$ScheduleWindowsTableUpdateCompanionBuilder =
    ScheduleWindowsCompanion Function({
      Value<int> id,
      Value<String> membershipId,
      Value<String> dayOfWeek,
      Value<String> startTime,
      Value<String> endTime,
    });

final class $$ScheduleWindowsTableReferences
    extends
        BaseReferences<_$AppDatabase, $ScheduleWindowsTable, ScheduleWindow> {
  $$ScheduleWindowsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MembershipsTable _membershipIdTable(_$AppDatabase db) => db
      .memberships
      .createAlias('schedule_windows__membership_id__memberships__id');

  $$MembershipsTableProcessedTableManager get membershipId {
    final $_column = $_itemColumn<String>('membership_id')!;

    final manager = $$MembershipsTableTableManager(
      $_db,
      $_db.memberships,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_membershipIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ScheduleWindowsTableFilterComposer
    extends Composer<_$AppDatabase, $ScheduleWindowsTable> {
  $$ScheduleWindowsTableFilterComposer({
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

  ColumnFilters<String> get dayOfWeek => $composableBuilder(
    column: $table.dayOfWeek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnFilters(column),
  );

  $$MembershipsTableFilterComposer get membershipId {
    final $$MembershipsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.membershipId,
      referencedTable: $db.memberships,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembershipsTableFilterComposer(
            $db: $db,
            $table: $db.memberships,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduleWindowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ScheduleWindowsTable> {
  $$ScheduleWindowsTableOrderingComposer({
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

  ColumnOrderings<String> get dayOfWeek => $composableBuilder(
    column: $table.dayOfWeek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnOrderings(column),
  );

  $$MembershipsTableOrderingComposer get membershipId {
    final $$MembershipsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.membershipId,
      referencedTable: $db.memberships,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembershipsTableOrderingComposer(
            $db: $db,
            $table: $db.memberships,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduleWindowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScheduleWindowsTable> {
  $$ScheduleWindowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dayOfWeek =>
      $composableBuilder(column: $table.dayOfWeek, builder: (column) => column);

  GeneratedColumn<String> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<String> get endTime =>
      $composableBuilder(column: $table.endTime, builder: (column) => column);

  $$MembershipsTableAnnotationComposer get membershipId {
    final $$MembershipsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.membershipId,
      referencedTable: $db.memberships,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembershipsTableAnnotationComposer(
            $db: $db,
            $table: $db.memberships,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduleWindowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScheduleWindowsTable,
          ScheduleWindow,
          $$ScheduleWindowsTableFilterComposer,
          $$ScheduleWindowsTableOrderingComposer,
          $$ScheduleWindowsTableAnnotationComposer,
          $$ScheduleWindowsTableCreateCompanionBuilder,
          $$ScheduleWindowsTableUpdateCompanionBuilder,
          (ScheduleWindow, $$ScheduleWindowsTableReferences),
          ScheduleWindow,
          PrefetchHooks Function({bool membershipId})
        > {
  $$ScheduleWindowsTableTableManager(
    _$AppDatabase db,
    $ScheduleWindowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScheduleWindowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScheduleWindowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScheduleWindowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> membershipId = const Value.absent(),
                Value<String> dayOfWeek = const Value.absent(),
                Value<String> startTime = const Value.absent(),
                Value<String> endTime = const Value.absent(),
              }) => ScheduleWindowsCompanion(
                id: id,
                membershipId: membershipId,
                dayOfWeek: dayOfWeek,
                startTime: startTime,
                endTime: endTime,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String membershipId,
                required String dayOfWeek,
                required String startTime,
                required String endTime,
              }) => ScheduleWindowsCompanion.insert(
                id: id,
                membershipId: membershipId,
                dayOfWeek: dayOfWeek,
                startTime: startTime,
                endTime: endTime,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScheduleWindowsTable, ScheduleWindow>(table),
                  $$ScheduleWindowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({membershipId = false}) {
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
                    if (membershipId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.membershipId,
                        referencedTable: $$ScheduleWindowsTableReferences
                            ._membershipIdTable(db),
                        referencedColumn: $$ScheduleWindowsTableReferences
                            ._membershipIdTable(db)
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

typedef $$ScheduleWindowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScheduleWindowsTable,
      ScheduleWindow,
      $$ScheduleWindowsTableFilterComposer,
      $$ScheduleWindowsTableOrderingComposer,
      $$ScheduleWindowsTableAnnotationComposer,
      $$ScheduleWindowsTableCreateCompanionBuilder,
      $$ScheduleWindowsTableUpdateCompanionBuilder,
      (ScheduleWindow, $$ScheduleWindowsTableReferences),
      ScheduleWindow,
      PrefetchHooks Function({bool membershipId})
    >;
typedef $$GateAccessesTableCreateCompanionBuilder =
    GateAccessesCompanion Function({
      required String membershipId,
      required String gateId,
      required String name,
      Value<String?> type,
      required bool allowed,
      Value<String?> restrictedAt,
      Value<int> rowid,
    });
typedef $$GateAccessesTableUpdateCompanionBuilder =
    GateAccessesCompanion Function({
      Value<String> membershipId,
      Value<String> gateId,
      Value<String> name,
      Value<String?> type,
      Value<bool> allowed,
      Value<String?> restrictedAt,
      Value<int> rowid,
    });

final class $$GateAccessesTableReferences
    extends
        BaseReferences<_$AppDatabase, $GateAccessesTable, GateAccessesData> {
  $$GateAccessesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MembershipsTable _membershipIdTable(_$AppDatabase db) => db
      .memberships
      .createAlias('gate_accesses__membership_id__memberships__id');

  $$MembershipsTableProcessedTableManager get membershipId {
    final $_column = $_itemColumn<String>('membership_id')!;

    final manager = $$MembershipsTableTableManager(
      $_db,
      $_db.memberships,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_membershipIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GateAccessesTableFilterComposer
    extends Composer<_$AppDatabase, $GateAccessesTable> {
  $$GateAccessesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get gateId => $composableBuilder(
    column: $table.gateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allowed => $composableBuilder(
    column: $table.allowed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get restrictedAt => $composableBuilder(
    column: $table.restrictedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MembershipsTableFilterComposer get membershipId {
    final $$MembershipsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.membershipId,
      referencedTable: $db.memberships,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembershipsTableFilterComposer(
            $db: $db,
            $table: $db.memberships,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GateAccessesTableOrderingComposer
    extends Composer<_$AppDatabase, $GateAccessesTable> {
  $$GateAccessesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get gateId => $composableBuilder(
    column: $table.gateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allowed => $composableBuilder(
    column: $table.allowed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get restrictedAt => $composableBuilder(
    column: $table.restrictedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MembershipsTableOrderingComposer get membershipId {
    final $$MembershipsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.membershipId,
      referencedTable: $db.memberships,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembershipsTableOrderingComposer(
            $db: $db,
            $table: $db.memberships,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GateAccessesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GateAccessesTable> {
  $$GateAccessesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get gateId =>
      $composableBuilder(column: $table.gateId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<bool> get allowed =>
      $composableBuilder(column: $table.allowed, builder: (column) => column);

  GeneratedColumn<String> get restrictedAt => $composableBuilder(
    column: $table.restrictedAt,
    builder: (column) => column,
  );

  $$MembershipsTableAnnotationComposer get membershipId {
    final $$MembershipsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.membershipId,
      referencedTable: $db.memberships,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembershipsTableAnnotationComposer(
            $db: $db,
            $table: $db.memberships,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GateAccessesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GateAccessesTable,
          GateAccessesData,
          $$GateAccessesTableFilterComposer,
          $$GateAccessesTableOrderingComposer,
          $$GateAccessesTableAnnotationComposer,
          $$GateAccessesTableCreateCompanionBuilder,
          $$GateAccessesTableUpdateCompanionBuilder,
          (GateAccessesData, $$GateAccessesTableReferences),
          GateAccessesData,
          PrefetchHooks Function({bool membershipId})
        > {
  $$GateAccessesTableTableManager(_$AppDatabase db, $GateAccessesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GateAccessesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GateAccessesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GateAccessesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> membershipId = const Value.absent(),
                Value<String> gateId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> type = const Value.absent(),
                Value<bool> allowed = const Value.absent(),
                Value<String?> restrictedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GateAccessesCompanion(
                membershipId: membershipId,
                gateId: gateId,
                name: name,
                type: type,
                allowed: allowed,
                restrictedAt: restrictedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String membershipId,
                required String gateId,
                required String name,
                Value<String?> type = const Value.absent(),
                required bool allowed,
                Value<String?> restrictedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GateAccessesCompanion.insert(
                membershipId: membershipId,
                gateId: gateId,
                name: name,
                type: type,
                allowed: allowed,
                restrictedAt: restrictedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GateAccessesTable, GateAccessesData>(table),
                  $$GateAccessesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({membershipId = false}) {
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
                    if (membershipId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.membershipId,
                        referencedTable: $$GateAccessesTableReferences
                            ._membershipIdTable(db),
                        referencedColumn: $$GateAccessesTableReferences
                            ._membershipIdTable(db)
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

typedef $$GateAccessesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GateAccessesTable,
      GateAccessesData,
      $$GateAccessesTableFilterComposer,
      $$GateAccessesTableOrderingComposer,
      $$GateAccessesTableAnnotationComposer,
      $$GateAccessesTableCreateCompanionBuilder,
      $$GateAccessesTableUpdateCompanionBuilder,
      (GateAccessesData, $$GateAccessesTableReferences),
      GateAccessesData,
      PrefetchHooks Function({bool membershipId})
    >;
typedef $$ServiceAccessesTableCreateCompanionBuilder =
    ServiceAccessesCompanion Function({
      required String membershipId,
      required String service,
      required bool allowed,
      Value<String?> restrictedAt,
      Value<int> rowid,
    });
typedef $$ServiceAccessesTableUpdateCompanionBuilder =
    ServiceAccessesCompanion Function({
      Value<String> membershipId,
      Value<String> service,
      Value<bool> allowed,
      Value<String?> restrictedAt,
      Value<int> rowid,
    });

final class $$ServiceAccessesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ServiceAccessesTable,
          ServiceAccessesData
        > {
  $$ServiceAccessesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MembershipsTable _membershipIdTable(_$AppDatabase db) => db
      .memberships
      .createAlias('service_accesses__membership_id__memberships__id');

  $$MembershipsTableProcessedTableManager get membershipId {
    final $_column = $_itemColumn<String>('membership_id')!;

    final manager = $$MembershipsTableTableManager(
      $_db,
      $_db.memberships,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_membershipIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ServiceAccessesTableFilterComposer
    extends Composer<_$AppDatabase, $ServiceAccessesTable> {
  $$ServiceAccessesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get service => $composableBuilder(
    column: $table.service,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allowed => $composableBuilder(
    column: $table.allowed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get restrictedAt => $composableBuilder(
    column: $table.restrictedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MembershipsTableFilterComposer get membershipId {
    final $$MembershipsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.membershipId,
      referencedTable: $db.memberships,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembershipsTableFilterComposer(
            $db: $db,
            $table: $db.memberships,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ServiceAccessesTableOrderingComposer
    extends Composer<_$AppDatabase, $ServiceAccessesTable> {
  $$ServiceAccessesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get service => $composableBuilder(
    column: $table.service,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allowed => $composableBuilder(
    column: $table.allowed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get restrictedAt => $composableBuilder(
    column: $table.restrictedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MembershipsTableOrderingComposer get membershipId {
    final $$MembershipsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.membershipId,
      referencedTable: $db.memberships,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembershipsTableOrderingComposer(
            $db: $db,
            $table: $db.memberships,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ServiceAccessesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ServiceAccessesTable> {
  $$ServiceAccessesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get service =>
      $composableBuilder(column: $table.service, builder: (column) => column);

  GeneratedColumn<bool> get allowed =>
      $composableBuilder(column: $table.allowed, builder: (column) => column);

  GeneratedColumn<String> get restrictedAt => $composableBuilder(
    column: $table.restrictedAt,
    builder: (column) => column,
  );

  $$MembershipsTableAnnotationComposer get membershipId {
    final $$MembershipsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.membershipId,
      referencedTable: $db.memberships,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembershipsTableAnnotationComposer(
            $db: $db,
            $table: $db.memberships,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ServiceAccessesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ServiceAccessesTable,
          ServiceAccessesData,
          $$ServiceAccessesTableFilterComposer,
          $$ServiceAccessesTableOrderingComposer,
          $$ServiceAccessesTableAnnotationComposer,
          $$ServiceAccessesTableCreateCompanionBuilder,
          $$ServiceAccessesTableUpdateCompanionBuilder,
          (ServiceAccessesData, $$ServiceAccessesTableReferences),
          ServiceAccessesData,
          PrefetchHooks Function({bool membershipId})
        > {
  $$ServiceAccessesTableTableManager(
    _$AppDatabase db,
    $ServiceAccessesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServiceAccessesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServiceAccessesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServiceAccessesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> membershipId = const Value.absent(),
                Value<String> service = const Value.absent(),
                Value<bool> allowed = const Value.absent(),
                Value<String?> restrictedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ServiceAccessesCompanion(
                membershipId: membershipId,
                service: service,
                allowed: allowed,
                restrictedAt: restrictedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String membershipId,
                required String service,
                required bool allowed,
                Value<String?> restrictedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ServiceAccessesCompanion.insert(
                membershipId: membershipId,
                service: service,
                allowed: allowed,
                restrictedAt: restrictedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ServiceAccessesTable, ServiceAccessesData>(
                    table,
                  ),
                  $$ServiceAccessesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({membershipId = false}) {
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
                    if (membershipId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.membershipId,
                        referencedTable: $$ServiceAccessesTableReferences
                            ._membershipIdTable(db),
                        referencedColumn: $$ServiceAccessesTableReferences
                            ._membershipIdTable(db)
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

typedef $$ServiceAccessesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ServiceAccessesTable,
      ServiceAccessesData,
      $$ServiceAccessesTableFilterComposer,
      $$ServiceAccessesTableOrderingComposer,
      $$ServiceAccessesTableAnnotationComposer,
      $$ServiceAccessesTableCreateCompanionBuilder,
      $$ServiceAccessesTableUpdateCompanionBuilder,
      (ServiceAccessesData, $$ServiceAccessesTableReferences),
      ServiceAccessesData,
      PrefetchHooks Function({bool membershipId})
    >;
typedef $$ControllersTableCreateCompanionBuilder =
    ControllersCompanion Function({
      required String id,
      required String contractId,
      Value<String?> name,
      required String bleName,
      Value<int> rowid,
    });
typedef $$ControllersTableUpdateCompanionBuilder =
    ControllersCompanion Function({
      Value<String> id,
      Value<String> contractId,
      Value<String?> name,
      Value<String> bleName,
      Value<int> rowid,
    });

final class $$ControllersTableReferences
    extends BaseReferences<_$AppDatabase, $ControllersTable, Controller> {
  $$ControllersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ControllerGatesTable, List<ControllerGate>>
  _controllerGatesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.controllerGates,
    aliasName: 'controllers__id__controller_gates__controller_id',
  );

  $$ControllerGatesTableProcessedTableManager get controllerGatesRefs {
    final manager = $$ControllerGatesTableTableManager(
      $_db,
      $_db.controllerGates,
    ).filter((f) => f.controllerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _controllerGatesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ControllersTableFilterComposer
    extends Composer<_$AppDatabase, $ControllersTable> {
  $$ControllersTableFilterComposer({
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

  ColumnFilters<String> get contractId => $composableBuilder(
    column: $table.contractId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bleName => $composableBuilder(
    column: $table.bleName,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> controllerGatesRefs(
    Expression<bool> Function($$ControllerGatesTableFilterComposer f) f,
  ) {
    final $$ControllerGatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.controllerGates,
      getReferencedColumn: (t) => t.controllerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ControllerGatesTableFilterComposer(
            $db: $db,
            $table: $db.controllerGates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ControllersTableOrderingComposer
    extends Composer<_$AppDatabase, $ControllersTable> {
  $$ControllersTableOrderingComposer({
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

  ColumnOrderings<String> get contractId => $composableBuilder(
    column: $table.contractId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bleName => $composableBuilder(
    column: $table.bleName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ControllersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ControllersTable> {
  $$ControllersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get contractId => $composableBuilder(
    column: $table.contractId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get bleName =>
      $composableBuilder(column: $table.bleName, builder: (column) => column);

  Expression<T> controllerGatesRefs<T extends Object>(
    Expression<T> Function($$ControllerGatesTableAnnotationComposer a) f,
  ) {
    final $$ControllerGatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.controllerGates,
      getReferencedColumn: (t) => t.controllerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ControllerGatesTableAnnotationComposer(
            $db: $db,
            $table: $db.controllerGates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ControllersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ControllersTable,
          Controller,
          $$ControllersTableFilterComposer,
          $$ControllersTableOrderingComposer,
          $$ControllersTableAnnotationComposer,
          $$ControllersTableCreateCompanionBuilder,
          $$ControllersTableUpdateCompanionBuilder,
          (Controller, $$ControllersTableReferences),
          Controller,
          PrefetchHooks Function({bool controllerGatesRefs})
        > {
  $$ControllersTableTableManager(_$AppDatabase db, $ControllersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ControllersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ControllersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ControllersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> contractId = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<String> bleName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ControllersCompanion(
                id: id,
                contractId: contractId,
                name: name,
                bleName: bleName,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String contractId,
                Value<String?> name = const Value.absent(),
                required String bleName,
                Value<int> rowid = const Value.absent(),
              }) => ControllersCompanion.insert(
                id: id,
                contractId: contractId,
                name: name,
                bleName: bleName,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ControllersTable, Controller>(table),
                  $$ControllersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({controllerGatesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (controllerGatesRefs) db.controllerGates,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (controllerGatesRefs)
                    await $_getPrefetchedData<
                      Controller,
                      $ControllersTable,
                      ControllerGate
                    >(
                      currentTable: table,
                      referencedTable: $$ControllersTableReferences
                          ._controllerGatesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ControllersTableReferences(
                            db,
                            table,
                            p0,
                          ).controllerGatesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.controllerId == item.id,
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

typedef $$ControllersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ControllersTable,
      Controller,
      $$ControllersTableFilterComposer,
      $$ControllersTableOrderingComposer,
      $$ControllersTableAnnotationComposer,
      $$ControllersTableCreateCompanionBuilder,
      $$ControllersTableUpdateCompanionBuilder,
      (Controller, $$ControllersTableReferences),
      Controller,
      PrefetchHooks Function({bool controllerGatesRefs})
    >;
typedef $$ControllerGatesTableCreateCompanionBuilder =
    ControllerGatesCompanion Function({
      required String controllerId,
      required String gateId,
      Value<int> rowid,
    });
typedef $$ControllerGatesTableUpdateCompanionBuilder =
    ControllerGatesCompanion Function({
      Value<String> controllerId,
      Value<String> gateId,
      Value<int> rowid,
    });

final class $$ControllerGatesTableReferences
    extends
        BaseReferences<_$AppDatabase, $ControllerGatesTable, ControllerGate> {
  $$ControllerGatesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ControllersTable _controllerIdTable(_$AppDatabase db) => db
      .controllers
      .createAlias('controller_gates__controller_id__controllers__id');

  $$ControllersTableProcessedTableManager get controllerId {
    final $_column = $_itemColumn<String>('controller_id')!;

    final manager = $$ControllersTableTableManager(
      $_db,
      $_db.controllers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_controllerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ControllerGatesTableFilterComposer
    extends Composer<_$AppDatabase, $ControllerGatesTable> {
  $$ControllerGatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get gateId => $composableBuilder(
    column: $table.gateId,
    builder: (column) => ColumnFilters(column),
  );

  $$ControllersTableFilterComposer get controllerId {
    final $$ControllersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.controllerId,
      referencedTable: $db.controllers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ControllersTableFilterComposer(
            $db: $db,
            $table: $db.controllers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ControllerGatesTableOrderingComposer
    extends Composer<_$AppDatabase, $ControllerGatesTable> {
  $$ControllerGatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get gateId => $composableBuilder(
    column: $table.gateId,
    builder: (column) => ColumnOrderings(column),
  );

  $$ControllersTableOrderingComposer get controllerId {
    final $$ControllersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.controllerId,
      referencedTable: $db.controllers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ControllersTableOrderingComposer(
            $db: $db,
            $table: $db.controllers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ControllerGatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ControllerGatesTable> {
  $$ControllerGatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get gateId =>
      $composableBuilder(column: $table.gateId, builder: (column) => column);

  $$ControllersTableAnnotationComposer get controllerId {
    final $$ControllersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.controllerId,
      referencedTable: $db.controllers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ControllersTableAnnotationComposer(
            $db: $db,
            $table: $db.controllers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ControllerGatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ControllerGatesTable,
          ControllerGate,
          $$ControllerGatesTableFilterComposer,
          $$ControllerGatesTableOrderingComposer,
          $$ControllerGatesTableAnnotationComposer,
          $$ControllerGatesTableCreateCompanionBuilder,
          $$ControllerGatesTableUpdateCompanionBuilder,
          (ControllerGate, $$ControllerGatesTableReferences),
          ControllerGate,
          PrefetchHooks Function({bool controllerId})
        > {
  $$ControllerGatesTableTableManager(
    _$AppDatabase db,
    $ControllerGatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ControllerGatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ControllerGatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ControllerGatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> controllerId = const Value.absent(),
                Value<String> gateId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ControllerGatesCompanion(
                controllerId: controllerId,
                gateId: gateId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String controllerId,
                required String gateId,
                Value<int> rowid = const Value.absent(),
              }) => ControllerGatesCompanion.insert(
                controllerId: controllerId,
                gateId: gateId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ControllerGatesTable, ControllerGate>(table),
                  $$ControllerGatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({controllerId = false}) {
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
                    if (controllerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.controllerId,
                        referencedTable: $$ControllerGatesTableReferences
                            ._controllerIdTable(db),
                        referencedColumn: $$ControllerGatesTableReferences
                            ._controllerIdTable(db)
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

typedef $$ControllerGatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ControllerGatesTable,
      ControllerGate,
      $$ControllerGatesTableFilterComposer,
      $$ControllerGatesTableOrderingComposer,
      $$ControllerGatesTableAnnotationComposer,
      $$ControllerGatesTableCreateCompanionBuilder,
      $$ControllerGatesTableUpdateCompanionBuilder,
      (ControllerGate, $$ControllerGatesTableReferences),
      ControllerGate,
      PrefetchHooks Function({bool controllerId})
    >;
typedef $$SyncStatesTableCreateCompanionBuilder = SyncStatesCompanion Function({
  Value<int> id,
  required DateTime syncedAt,
  required int validityDays,
});
typedef $$SyncStatesTableUpdateCompanionBuilder = SyncStatesCompanion Function({
  Value<int> id,
  Value<DateTime> syncedAt,
  Value<int> validityDays,
});

class $$SyncStatesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncStatesTable> {
  $$SyncStatesTableFilterComposer({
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

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get validityDays => $composableBuilder(
    column: $table.validityDays,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncStatesTable> {
  $$SyncStatesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get validityDays => $composableBuilder(
    column: $table.validityDays,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncStatesTable> {
  $$SyncStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);

  GeneratedColumn<int> get validityDays => $composableBuilder(
    column: $table.validityDays,
    builder: (column) => column,
  );
}

class $$SyncStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncStatesTable,
          SyncState,
          $$SyncStatesTableFilterComposer,
          $$SyncStatesTableOrderingComposer,
          $$SyncStatesTableAnnotationComposer,
          $$SyncStatesTableCreateCompanionBuilder,
          $$SyncStatesTableUpdateCompanionBuilder,
          (
            SyncState,
            BaseReferences<_$AppDatabase, $SyncStatesTable, SyncState>,
          ),
          SyncState,
          PrefetchHooks Function()
        > {
  $$SyncStatesTableTableManager(_$AppDatabase db, $SyncStatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> syncedAt = const Value.absent(),
                Value<int> validityDays = const Value.absent(),
              }) => SyncStatesCompanion(
                id: id,
                syncedAt: syncedAt,
                validityDays: validityDays,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime syncedAt,
                required int validityDays,
              }) => SyncStatesCompanion.insert(
                id: id,
                syncedAt: syncedAt,
                validityDays: validityDays,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncStatesTable, SyncState>(table),
                  BaseReferences<_$AppDatabase, $SyncStatesTable, SyncState>(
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

typedef $$SyncStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncStatesTable,
      SyncState,
      $$SyncStatesTableFilterComposer,
      $$SyncStatesTableOrderingComposer,
      $$SyncStatesTableAnnotationComposer,
      $$SyncStatesTableCreateCompanionBuilder,
      $$SyncStatesTableUpdateCompanionBuilder,
      (SyncState, BaseReferences<_$AppDatabase, $SyncStatesTable, SyncState>),
      SyncState,
      PrefetchHooks Function()
    >;
typedef $$UsersTableCreateCompanionBuilder = UsersCompanion Function({
  required String id,
  required String fullName,
  required String phone,
  Value<String?> deviceName,
  Value<DateTime?> deviceBoundAt,
  Value<int> rowid,
});
typedef $$UsersTableUpdateCompanionBuilder = UsersCompanion Function({
  Value<String> id,
  Value<String> fullName,
  Value<String> phone,
  Value<String?> deviceName,
  Value<DateTime?> deviceBoundAt,
  Value<int> rowid,
});

class $$UsersTableFilterComposer extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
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

  ColumnFilters<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deviceBoundAt => $composableBuilder(
    column: $table.deviceBoundAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsersTableOrderingComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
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

  ColumnOrderings<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deviceBoundAt => $composableBuilder(
    column: $table.deviceBoundAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deviceBoundAt => $composableBuilder(
    column: $table.deviceBoundAt,
    builder: (column) => column,
  );
}

class $$UsersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsersTable,
          User,
          $$UsersTableFilterComposer,
          $$UsersTableOrderingComposer,
          $$UsersTableAnnotationComposer,
          $$UsersTableCreateCompanionBuilder,
          $$UsersTableUpdateCompanionBuilder,
          (User, BaseReferences<_$AppDatabase, $UsersTable, User>),
          User,
          PrefetchHooks Function()
        > {
  $$UsersTableTableManager(_$AppDatabase db, $UsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> fullName = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<String?> deviceName = const Value.absent(),
                Value<DateTime?> deviceBoundAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion(
                id: id,
                fullName: fullName,
                phone: phone,
                deviceName: deviceName,
                deviceBoundAt: deviceBoundAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String fullName,
                required String phone,
                Value<String?> deviceName = const Value.absent(),
                Value<DateTime?> deviceBoundAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion.insert(
                id: id,
                fullName: fullName,
                phone: phone,
                deviceName: deviceName,
                deviceBoundAt: deviceBoundAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsersTable, User>(table),
                  BaseReferences<_$AppDatabase, $UsersTable, User>(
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

typedef $$UsersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsersTable,
      User,
      $$UsersTableFilterComposer,
      $$UsersTableOrderingComposer,
      $$UsersTableAnnotationComposer,
      $$UsersTableCreateCompanionBuilder,
      $$UsersTableUpdateCompanionBuilder,
      (User, BaseReferences<_$AppDatabase, $UsersTable, User>),
      User,
      PrefetchHooks Function()
    >;
typedef $$PreferencesTableCreateCompanionBuilder =
    PreferencesCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$PreferencesTableUpdateCompanionBuilder =
    PreferencesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$PreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $PreferencesTable> {
  $$PreferencesTableFilterComposer({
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

class $$PreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $PreferencesTable> {
  $$PreferencesTableOrderingComposer({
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

class $$PreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PreferencesTable> {
  $$PreferencesTableAnnotationComposer({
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

class $$PreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PreferencesTable,
          Preference,
          $$PreferencesTableFilterComposer,
          $$PreferencesTableOrderingComposer,
          $$PreferencesTableAnnotationComposer,
          $$PreferencesTableCreateCompanionBuilder,
          $$PreferencesTableUpdateCompanionBuilder,
          (
            Preference,
            BaseReferences<_$AppDatabase, $PreferencesTable, Preference>,
          ),
          Preference,
          PrefetchHooks Function()
        > {
  $$PreferencesTableTableManager(_$AppDatabase db, $PreferencesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => PreferencesCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => PreferencesCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PreferencesTable, Preference>(table),
                  BaseReferences<_$AppDatabase, $PreferencesTable, Preference>(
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

typedef $$PreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PreferencesTable,
      Preference,
      $$PreferencesTableFilterComposer,
      $$PreferencesTableOrderingComposer,
      $$PreferencesTableAnnotationComposer,
      $$PreferencesTableCreateCompanionBuilder,
      $$PreferencesTableUpdateCompanionBuilder,
      (
        Preference,
        BaseReferences<_$AppDatabase, $PreferencesTable, Preference>,
      ),
      Preference,
      PrefetchHooks Function()
    >;
typedef $$DeviceSettingsTableCreateCompanionBuilder =
    DeviceSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$DeviceSettingsTableUpdateCompanionBuilder =
    DeviceSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$DeviceSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $DeviceSettingsTable> {
  $$DeviceSettingsTableFilterComposer({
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

class $$DeviceSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $DeviceSettingsTable> {
  $$DeviceSettingsTableOrderingComposer({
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

class $$DeviceSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeviceSettingsTable> {
  $$DeviceSettingsTableAnnotationComposer({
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

class $$DeviceSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeviceSettingsTable,
          DeviceSetting,
          $$DeviceSettingsTableFilterComposer,
          $$DeviceSettingsTableOrderingComposer,
          $$DeviceSettingsTableAnnotationComposer,
          $$DeviceSettingsTableCreateCompanionBuilder,
          $$DeviceSettingsTableUpdateCompanionBuilder,
          (
            DeviceSetting,
            BaseReferences<_$AppDatabase, $DeviceSettingsTable, DeviceSetting>,
          ),
          DeviceSetting,
          PrefetchHooks Function()
        > {
  $$DeviceSettingsTableTableManager(
    _$AppDatabase db,
    $DeviceSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeviceSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeviceSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeviceSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => DeviceSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => DeviceSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeviceSettingsTable, DeviceSetting>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DeviceSettingsTable,
                    DeviceSetting
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DeviceSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeviceSettingsTable,
      DeviceSetting,
      $$DeviceSettingsTableFilterComposer,
      $$DeviceSettingsTableOrderingComposer,
      $$DeviceSettingsTableAnnotationComposer,
      $$DeviceSettingsTableCreateCompanionBuilder,
      $$DeviceSettingsTableUpdateCompanionBuilder,
      (
        DeviceSetting,
        BaseReferences<_$AppDatabase, $DeviceSettingsTable, DeviceSetting>,
      ),
      DeviceSetting,
      PrefetchHooks Function()
    >;
typedef $$PendingEventsTableCreateCompanionBuilder =
    PendingEventsCompanion Function({
      required String id,
      required String userId,
      required String gateId,
      required String membershipId,
      required String direction,
      required String result,
      Value<String?> reason,
      required int occurredAtMs,
      required String userFullName,
      required String userPhone,
      required String unitLabel,
      required String contractName,
      required String gateName,
      Value<int> rowid,
    });
typedef $$PendingEventsTableUpdateCompanionBuilder =
    PendingEventsCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String> gateId,
      Value<String> membershipId,
      Value<String> direction,
      Value<String> result,
      Value<String?> reason,
      Value<int> occurredAtMs,
      Value<String> userFullName,
      Value<String> userPhone,
      Value<String> unitLabel,
      Value<String> contractName,
      Value<String> gateName,
      Value<int> rowid,
    });

class $$PendingEventsTableFilterComposer
    extends Composer<_$AppDatabase, $PendingEventsTable> {
  $$PendingEventsTableFilterComposer({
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

  ColumnFilters<String> get gateId => $composableBuilder(
    column: $table.gateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAtMs => $composableBuilder(
    column: $table.occurredAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userFullName => $composableBuilder(
    column: $table.userFullName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userPhone => $composableBuilder(
    column: $table.userPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitLabel => $composableBuilder(
    column: $table.unitLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contractName => $composableBuilder(
    column: $table.contractName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gateName => $composableBuilder(
    column: $table.gateName,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingEventsTable> {
  $$PendingEventsTableOrderingComposer({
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

  ColumnOrderings<String> get gateId => $composableBuilder(
    column: $table.gateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAtMs => $composableBuilder(
    column: $table.occurredAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userFullName => $composableBuilder(
    column: $table.userFullName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userPhone => $composableBuilder(
    column: $table.userPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitLabel => $composableBuilder(
    column: $table.unitLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contractName => $composableBuilder(
    column: $table.contractName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gateName => $composableBuilder(
    column: $table.gateName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingEventsTable> {
  $$PendingEventsTableAnnotationComposer({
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

  GeneratedColumn<String> get gateId =>
      $composableBuilder(column: $table.gateId, builder: (column) => column);

  GeneratedColumn<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<String> get result =>
      $composableBuilder(column: $table.result, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<int> get occurredAtMs => $composableBuilder(
    column: $table.occurredAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userFullName => $composableBuilder(
    column: $table.userFullName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userPhone =>
      $composableBuilder(column: $table.userPhone, builder: (column) => column);

  GeneratedColumn<String> get unitLabel =>
      $composableBuilder(column: $table.unitLabel, builder: (column) => column);

  GeneratedColumn<String> get contractName => $composableBuilder(
    column: $table.contractName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get gateName =>
      $composableBuilder(column: $table.gateName, builder: (column) => column);
}

class $$PendingEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingEventsTable,
          PendingEvent,
          $$PendingEventsTableFilterComposer,
          $$PendingEventsTableOrderingComposer,
          $$PendingEventsTableAnnotationComposer,
          $$PendingEventsTableCreateCompanionBuilder,
          $$PendingEventsTableUpdateCompanionBuilder,
          (
            PendingEvent,
            BaseReferences<_$AppDatabase, $PendingEventsTable, PendingEvent>,
          ),
          PendingEvent,
          PrefetchHooks Function()
        > {
  $$PendingEventsTableTableManager(_$AppDatabase db, $PendingEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> gateId = const Value.absent(),
                Value<String> membershipId = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<String> result = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<int> occurredAtMs = const Value.absent(),
                Value<String> userFullName = const Value.absent(),
                Value<String> userPhone = const Value.absent(),
                Value<String> unitLabel = const Value.absent(),
                Value<String> contractName = const Value.absent(),
                Value<String> gateName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingEventsCompanion(
                id: id,
                userId: userId,
                gateId: gateId,
                membershipId: membershipId,
                direction: direction,
                result: result,
                reason: reason,
                occurredAtMs: occurredAtMs,
                userFullName: userFullName,
                userPhone: userPhone,
                unitLabel: unitLabel,
                contractName: contractName,
                gateName: gateName,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required String gateId,
                required String membershipId,
                required String direction,
                required String result,
                Value<String?> reason = const Value.absent(),
                required int occurredAtMs,
                required String userFullName,
                required String userPhone,
                required String unitLabel,
                required String contractName,
                required String gateName,
                Value<int> rowid = const Value.absent(),
              }) => PendingEventsCompanion.insert(
                id: id,
                userId: userId,
                gateId: gateId,
                membershipId: membershipId,
                direction: direction,
                result: result,
                reason: reason,
                occurredAtMs: occurredAtMs,
                userFullName: userFullName,
                userPhone: userPhone,
                unitLabel: unitLabel,
                contractName: contractName,
                gateName: gateName,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendingEventsTable, PendingEvent>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PendingEventsTable,
                    PendingEvent
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingEventsTable,
      PendingEvent,
      $$PendingEventsTableFilterComposer,
      $$PendingEventsTableOrderingComposer,
      $$PendingEventsTableAnnotationComposer,
      $$PendingEventsTableCreateCompanionBuilder,
      $$PendingEventsTableUpdateCompanionBuilder,
      (
        PendingEvent,
        BaseReferences<_$AppDatabase, $PendingEventsTable, PendingEvent>,
      ),
      PendingEvent,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MembershipsTableTableManager get memberships =>
      $$MembershipsTableTableManager(_db, _db.memberships);
  $$ScheduleWindowsTableTableManager get scheduleWindows =>
      $$ScheduleWindowsTableTableManager(_db, _db.scheduleWindows);
  $$GateAccessesTableTableManager get gateAccesses =>
      $$GateAccessesTableTableManager(_db, _db.gateAccesses);
  $$ServiceAccessesTableTableManager get serviceAccesses =>
      $$ServiceAccessesTableTableManager(_db, _db.serviceAccesses);
  $$ControllersTableTableManager get controllers =>
      $$ControllersTableTableManager(_db, _db.controllers);
  $$ControllerGatesTableTableManager get controllerGates =>
      $$ControllerGatesTableTableManager(_db, _db.controllerGates);
  $$SyncStatesTableTableManager get syncStates =>
      $$SyncStatesTableTableManager(_db, _db.syncStates);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$PreferencesTableTableManager get preferences =>
      $$PreferencesTableTableManager(_db, _db.preferences);
  $$DeviceSettingsTableTableManager get deviceSettings =>
      $$DeviceSettingsTableTableManager(_db, _db.deviceSettings);
  $$PendingEventsTableTableManager get pendingEvents =>
      $$PendingEventsTableTableManager(_db, _db.pendingEvents);
}
