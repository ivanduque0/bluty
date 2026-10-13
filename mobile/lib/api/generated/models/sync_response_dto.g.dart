// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SyncResponseDto _$SyncResponseDtoFromJson(Map<String, dynamic> json) =>
    _SyncResponseDto(
      memberships: (json['memberships'] as List<dynamic>)
          .map((e) => SyncMembershipDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      controllers: (json['controllers'] as List<dynamic>)
          .map((e) => SyncControllerDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      syncedAt: DateTime.parse(json['syncedAt'] as String),
      validityDays: json['validityDays'] as num,
    );

Map<String, dynamic> _$SyncResponseDtoToJson(_SyncResponseDto instance) =>
    <String, dynamic>{
      'memberships': instance.memberships.map((e) => e.toJson()).toList(),
      'controllers': instance.controllers.map((e) => e.toJson()).toList(),
      'syncedAt': instance.syncedAt.toIso8601String(),
      'validityDays': instance.validityDays,
    };
