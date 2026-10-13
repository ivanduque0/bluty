// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service_access_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ServiceAccessDto _$ServiceAccessDtoFromJson(Map<String, dynamic> json) =>
    _ServiceAccessDto(
      service: ServiceAccessDtoService.fromJson(json['service'] as String),
      restrictedAt: json['restrictedAt'] == null
          ? null
          : ServiceAccessDtoRestrictedAt.fromJson(
              json['restrictedAt'] as String,
            ),
      allowed: json['allowed'] as bool,
    );

Map<String, dynamic> _$ServiceAccessDtoToJson(
  _ServiceAccessDto instance,
) => <String, dynamic>{
  'service': _$ServiceAccessDtoServiceEnumMap[instance.service]!,
  'restrictedAt': _$ServiceAccessDtoRestrictedAtEnumMap[instance.restrictedAt],
  'allowed': instance.allowed,
};

const _$ServiceAccessDtoServiceEnumMap = {
  ServiceAccessDtoService.remoteOpen: 'remote_open',
  ServiceAccessDtoService.bleOpen: 'ble_open',
  ServiceAccessDtoService.$unknown: r'$unknown',
};

const _$ServiceAccessDtoRestrictedAtEnumMap = {
  ServiceAccessDtoRestrictedAt.contract: 'contract',
  ServiceAccessDtoRestrictedAt.unit: 'unit',
  ServiceAccessDtoRestrictedAt.membership: 'membership',
  ServiceAccessDtoRestrictedAt.$unknown: r'$unknown',
};
