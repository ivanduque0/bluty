// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_snapshot_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EventSnapshotDto _$EventSnapshotDtoFromJson(Map<String, dynamic> json) =>
    _EventSnapshotDto(
      userFullName: json['userFullName'] as String,
      userPhone: json['userPhone'] as String,
      unitLabel: json['unitLabel'] as String,
      contractName: json['contractName'] as String,
      gateName: json['gateName'] as String,
    );

Map<String, dynamic> _$EventSnapshotDtoToJson(_EventSnapshotDto instance) =>
    <String, dynamic>{
      'userFullName': instance.userFullName,
      'userPhone': instance.userPhone,
      'unitLabel': instance.unitLabel,
      'contractName': instance.contractName,
      'gateName': instance.gateName,
    };
