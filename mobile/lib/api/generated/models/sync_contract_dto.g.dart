// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_contract_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SyncContractDto _$SyncContractDtoFromJson(Map<String, dynamic> json) =>
    _SyncContractDto(
      id: json['id'] as String,
      name: json['name'] as String,
      timezone: json['timezone'] as String,
      maxPrimaryPerUnit: json['maxPrimaryPerUnit'] as num,
      maxSecondaryPerUnit: json['maxSecondaryPerUnit'] as num,
      maxEmployeePerUnit: json['maxEmployeePerUnit'] as num,
    );

Map<String, dynamic> _$SyncContractDtoToJson(_SyncContractDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'timezone': instance.timezone,
      'maxPrimaryPerUnit': instance.maxPrimaryPerUnit,
      'maxSecondaryPerUnit': instance.maxSecondaryPerUnit,
      'maxEmployeePerUnit': instance.maxEmployeePerUnit,
    };
