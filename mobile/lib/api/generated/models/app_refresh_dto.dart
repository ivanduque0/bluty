// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_refresh_dto.freezed.dart';
part 'app_refresh_dto.g.dart';

@Freezed()
abstract class AppRefreshDto with _$AppRefreshDto {
  const factory AppRefreshDto({
    /// Refresh token from the last login or refresh. Single use.
    required String refreshToken,

    /// `ANDROID_ID` on Android; an app-generated UUID stored in the Keychain on iOS.
    required String deviceIdentifier,
  }) = _AppRefreshDto;
  
  factory AppRefreshDto.fromJson(Map<String, Object?> json) => _$AppRefreshDtoFromJson(json);
}
