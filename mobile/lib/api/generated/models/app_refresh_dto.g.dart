// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_refresh_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppRefreshDto _$AppRefreshDtoFromJson(Map<String, dynamic> json) =>
    _AppRefreshDto(
      refreshToken: json['refreshToken'] as String,
      deviceIdentifier: json['deviceIdentifier'] as String,
    );

Map<String, dynamic> _$AppRefreshDtoToJson(_AppRefreshDto instance) =>
    <String, dynamic>{
      'refreshToken': instance.refreshToken,
      'deviceIdentifier': instance.deviceIdentifier,
    };
