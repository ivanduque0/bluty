// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'app_profile_device_dto_platform.dart';

part 'app_profile_device_dto.freezed.dart';
part 'app_profile_device_dto.g.dart';

@Freezed()
abstract class AppProfileDeviceDto with _$AppProfileDeviceDto {
  const factory AppProfileDeviceDto({
    required String id,
    required String? name,
    required AppProfileDeviceDtoPlatform platform,
    required DateTime boundAt,
  }) = _AppProfileDeviceDto;
  
  factory AppProfileDeviceDto.fromJson(Map<String, Object?> json) => _$AppProfileDeviceDtoFromJson(json);
}
