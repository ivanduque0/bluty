// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/app_login_dto.dart';
import '../models/app_logout_dto.dart';
import '../models/app_profile_dto.dart';
import '../models/app_refresh_dto.dart';
import '../models/app_session_tokens_dto.dart';

part 'app_auth_client.g.dart';

@RestApi()
abstract class AppAuthClient {
  factory AppAuthClient(Dio dio, {String? baseUrl}) = _AppAuthClient;

  /// Log in with a phone number from this device (ADR-0007). The first login binds the.
  /// device; later logins only work from it until a CMS user releases it.
  @POST('/app/auth/login')
  Future<AppSessionTokensDto> appAuthLogin({
    @Body() required AppLoginDto body,
  });

  /// Exchange a refresh token for a new session, extending it. The token is rotated:.
  /// reusing an old one ends every session of the device. A different device identifier.
  /// means the app must log out and wipe its data.
  @POST('/app/auth/refresh')
  Future<AppSessionTokensDto> appAuthRefresh({
    @Body() required AppRefreshDto body,
  });

  /// Revoke a refresh token. Always succeeds. The device stays bound to the account.
  @POST('/app/auth/logout')
  Future<void> appAuthLogout({
    @Body() required AppLogoutDto body,
  });

  /// The logged-in user, this device and their memberships (suspended ones included).
  @GET('/app/me')
  Future<AppProfileDto> appAuthMe();
}
