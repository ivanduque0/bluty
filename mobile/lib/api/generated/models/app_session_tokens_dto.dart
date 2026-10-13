// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_session_tokens_dto.freezed.dart';
part 'app_session_tokens_dto.g.dart';

@Freezed()
abstract class AppSessionTokensDto with _$AppSessionTokensDto {
  const factory AppSessionTokensDto({
    /// JWT to send as `Authorization: Bearer <token>`.
    required String accessToken,

    /// Seconds until the access token expires.
    required num expiresIn,

    /// Opaque "<id>.<secret>" token for POST /app/auth/refresh. Rotated on every use, which.
    /// also extends the session: reusing an old one ends every session of the device.
    required String refreshToken,
  }) = _AppSessionTokensDto;
  
  factory AppSessionTokensDto.fromJson(Map<String, Object?> json) => _$AppSessionTokensDtoFromJson(json);
}
