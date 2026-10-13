// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_profile_device_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppProfileDeviceDto _$AppProfileDeviceDtoFromJson(Map<String, dynamic> json) =>
    _AppProfileDeviceDto(
      id: json['id'] as String,
      name: json['name'] as String?,
      platform: AppProfileDeviceDtoPlatform.fromJson(
        json['platform'] as String,
      ),
      boundAt: DateTime.parse(json['boundAt'] as String),
    );

Map<String, dynamic> _$AppProfileDeviceDtoToJson(
  _AppProfileDeviceDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'platform': _$AppProfileDeviceDtoPlatformEnumMap[instance.platform]!,
  'boundAt': instance.boundAt.toIso8601String(),
};

const _$AppProfileDeviceDtoPlatformEnumMap = {
  AppProfileDeviceDtoPlatform.ios: 'ios',
  AppProfileDeviceDtoPlatform.android: 'android',
  AppProfileDeviceDtoPlatform.$unknown: r'$unknown',
};
