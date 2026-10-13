// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_membership_contract_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppMembershipContractDto _$AppMembershipContractDtoFromJson(
  Map<String, dynamic> json,
) => _AppMembershipContractDto(
  id: json['id'] as String,
  name: json['name'] as String,
  timezone: json['timezone'] as String,
);

Map<String, dynamic> _$AppMembershipContractDtoToJson(
  _AppMembershipContractDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'timezone': instance.timezone,
};
