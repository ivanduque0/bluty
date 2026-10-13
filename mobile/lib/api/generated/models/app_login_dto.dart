// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'app_login_dto_platform.dart';

part 'app_login_dto.freezed.dart';
part 'app_login_dto.g.dart';

@Freezed()
abstract class AppLoginDto with _$AppLoginDto {
  const factory AppLoginDto({
    /// Numbers without a country code are read as Venezuelan.
    required String phone,
    required AppLoginDtoPlatform platform,

    /// `ANDROID_ID` on Android; an app-generated UUID stored in the Keychain on iOS.
    required String deviceIdentifier,

    /// Shown in the CMS so staff can recognise the phone.
    String? deviceName,
  }) = _AppLoginDto;
  
  factory AppLoginDto.fromJson(Map<String, Object?> json) => _$AppLoginDtoFromJson(json);
}
