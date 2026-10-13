// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_profile_user_dto.freezed.dart';
part 'app_profile_user_dto.g.dart';

@Freezed()
abstract class AppProfileUserDto with _$AppProfileUserDto {
  const factory AppProfileUserDto({
    required String id,
    required String fullName,
    required String phone,
    required String? email,
  }) = _AppProfileUserDto;
  
  factory AppProfileUserDto.fromJson(Map<String, Object?> json) => _$AppProfileUserDtoFromJson(json);
}
