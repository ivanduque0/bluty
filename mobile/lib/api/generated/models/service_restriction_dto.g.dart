// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service_restriction_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ServiceRestrictionDto _$ServiceRestrictionDtoFromJson(
  Map<String, dynamic> json,
) => _ServiceRestrictionDto(
  service: ServiceRestrictionDtoService.fromJson(json['service'] as String),
  createdByType: ServiceRestrictionDtoCreatedByType.fromJson(
    json['createdByType'] as String,
  ),
  id: json['id'] as String,
  createdById: json['createdById'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$ServiceRestrictionDtoToJson(
  _ServiceRestrictionDto instance,
) => <String, dynamic>{
  'service': _$ServiceRestrictionDtoServiceEnumMap[instance.service]!,
  'createdByType':
      _$ServiceRestrictionDtoCreatedByTypeEnumMap[instance.createdByType]!,
  'id': instance.id,
  'createdById': instance.createdById,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$ServiceRestrictionDtoServiceEnumMap = {
  ServiceRestrictionDtoService.remoteOpen: 'remote_open',
  ServiceRestrictionDtoService.bleOpen: 'ble_open',
  ServiceRestrictionDtoService.$unknown: r'$unknown',
};

const _$ServiceRestrictionDtoCreatedByTypeEnumMap = {
  ServiceRestrictionDtoCreatedByType.cmsUser: 'cms_user',
  ServiceRestrictionDtoCreatedByType.member: 'member',
  ServiceRestrictionDtoCreatedByType.$unknown: r'$unknown',
};
