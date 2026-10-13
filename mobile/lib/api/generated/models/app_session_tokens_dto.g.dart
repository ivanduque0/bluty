// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_session_tokens_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppSessionTokensDto _$AppSessionTokensDtoFromJson(Map<String, dynamic> json) =>
    _AppSessionTokensDto(
      accessToken: json['accessToken'] as String,
      expiresIn: json['expiresIn'] as num,
      refreshToken: json['refreshToken'] as String,
    );

Map<String, dynamic> _$AppSessionTokensDtoToJson(
  _AppSessionTokensDto instance,
) => <String, dynamic>{
  'accessToken': instance.accessToken,
  'expiresIn': instance.expiresIn,
  'refreshToken': instance.refreshToken,
};
