// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gate_restriction_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GateRestrictionDto _$GateRestrictionDtoFromJson(Map<String, dynamic> json) =>
    _GateRestrictionDto(
      createdByType: GateRestrictionDtoCreatedByType.fromJson(
        json['createdByType'] as String,
      ),
      id: json['id'] as String,
      gateId: json['gateId'] as String,
      gateName: json['gateName'] as String,
      createdById: json['createdById'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$GateRestrictionDtoToJson(_GateRestrictionDto instance) =>
    <String, dynamic>{
      'createdByType':
          _$GateRestrictionDtoCreatedByTypeEnumMap[instance.createdByType]!,
      'id': instance.id,
      'gateId': instance.gateId,
      'gateName': instance.gateName,
      'createdById': instance.createdById,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$GateRestrictionDtoCreatedByTypeEnumMap = {
  GateRestrictionDtoCreatedByType.cmsUser: 'cms_user',
  GateRestrictionDtoCreatedByType.member: 'member',
  GateRestrictionDtoCreatedByType.$unknown: r'$unknown',
};
