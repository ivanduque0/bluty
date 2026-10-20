// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_controller_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SyncControllerDto _$SyncControllerDtoFromJson(Map<String, dynamic> json) =>
    _SyncControllerDto(
      id: json['id'] as String,
      contractId: json['contractId'] as String,
      name: json['name'] as String,
      bleName: json['bleName'] as String,
      secret: json['secret'] as String,
      gateIds: (json['gateIds'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$SyncControllerDtoToJson(_SyncControllerDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'contractId': instance.contractId,
      'name': instance.name,
      'bleName': instance.bleName,
      'secret': instance.secret,
      'gateIds': instance.gateIds,
    };
