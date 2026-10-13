// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_login_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppLoginDto _$AppLoginDtoFromJson(Map<String, dynamic> json) => _AppLoginDto(
  phone: json['phone'] as String,
  platform: AppLoginDtoPlatform.fromJson(json['platform'] as String),
  deviceIdentifier: json['deviceIdentifier'] as String,
  deviceName: json['deviceName'] as String?,
);

Map<String, dynamic> _$AppLoginDtoToJson(_AppLoginDto instance) =>
    <String, dynamic>{
      'phone': instance.phone,
      'platform': _$AppLoginDtoPlatformEnumMap[instance.platform]!,
      'deviceIdentifier': instance.deviceIdentifier,
      'deviceName': instance.deviceName,
    };

const _$AppLoginDtoPlatformEnumMap = {
  AppLoginDtoPlatform.ios: 'ios',
  AppLoginDtoPlatform.android: 'android',
  AppLoginDtoPlatform.$unknown: r'$unknown',
};
