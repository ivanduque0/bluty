// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'app_membership_dto.dart';
import 'app_profile_device_dto.dart';
import 'app_profile_user_dto.dart';

part 'app_profile_dto.freezed.dart';
part 'app_profile_dto.g.dart';

@Freezed()
abstract class AppProfileDto with _$AppProfileDto {
  const factory AppProfileDto({
    required AppProfileUserDto user,
    required AppProfileDeviceDto device,

    /// Ordered by building name, then unit label.
    required List<AppMembershipDto> memberships,
  }) = _AppProfileDto;
  
  factory AppProfileDto.fromJson(Map<String, Object?> json) => _$AppProfileDtoFromJson(json);
}
