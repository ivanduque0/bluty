// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gate_access_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GateAccessDto _$GateAccessDtoFromJson(Map<String, dynamic> json) =>
    _GateAccessDto(
      type: GateAccessDtoType.fromJson(json['type'] as String),
      restrictedAt: json['restrictedAt'] == null
          ? null
          : GateAccessDtoRestrictedAt.fromJson(json['restrictedAt'] as String),
      gateId: json['gateId'] as String,
      name: json['name'] as String,
      allowed: json['allowed'] as bool,
    );

Map<String, dynamic> _$GateAccessDtoToJson(_GateAccessDto instance) =>
    <String, dynamic>{
      'type': _$GateAccessDtoTypeEnumMap[instance.type]!,
      'restrictedAt': _$GateAccessDtoRestrictedAtEnumMap[instance.restrictedAt],
      'gateId': instance.gateId,
      'name': instance.name,
      'allowed': instance.allowed,
    };

const _$GateAccessDtoTypeEnumMap = {
  GateAccessDtoType.vehicle: 'vehicle',
  GateAccessDtoType.pedestrian: 'pedestrian',
  GateAccessDtoType.$unknown: r'$unknown',
};

const _$GateAccessDtoRestrictedAtEnumMap = {
  GateAccessDtoRestrictedAt.contract: 'contract',
  GateAccessDtoRestrictedAt.unit: 'unit',
  GateAccessDtoRestrictedAt.membership: 'membership',
  GateAccessDtoRestrictedAt.$unknown: r'$unknown',
};
