// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_logout_dto.freezed.dart';
part 'app_logout_dto.g.dart';

@Freezed()
abstract class AppLogoutDto with _$AppLogoutDto {
  const factory AppLogoutDto({
    required String refreshToken,
  }) = _AppLogoutDto;
  
  factory AppLogoutDto.fromJson(Map<String, Object?> json) => _$AppLogoutDtoFromJson(json);
}
