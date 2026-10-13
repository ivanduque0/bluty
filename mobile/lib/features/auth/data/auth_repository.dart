import 'package:bluty/api/generated/bluty_api.dart';
import 'package:bluty/api/generated/models/app_login_dto.dart';
import 'package:bluty/api/generated/models/app_login_dto_platform.dart';
import 'package:bluty/api/generated/models/app_logout_dto.dart';
import 'package:bluty/api/generated/models/app_profile_dto.dart';
import 'package:bluty/core/result.dart';
import 'package:bluty/features/auth/data/device_identity.dart';
import 'package:bluty/features/auth/data/session_store.dart';
import 'package:bluty/features/auth/domain/auth_failure.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// Logging in with a phone number from this device, and the logged-in profile.
@lazySingleton
class AuthRepository {
  AuthRepository(this._api, this._session, this._device);

  final BlutyApi _api;
  final SessionStore _session;
  final DeviceIdentity _device;

  Future<bool> get hasSession => _session.hasSession;

  Stream<SignedOutReason> get signedOut => _session.signedOut;

  /// The first login binds this phone to the account; later ones only work from
  /// it.
  Future<Result<void, AuthFailure>> login(String phone) async {
    try {
      final tokens = await _api.appAuth.appAuthLogin(
        body: AppLoginDto(
          phone: phone.trim(),
          deviceIdentifier: await _device.identifier,
          deviceName: await _device.name,
          platform: _device.platform == 'android'
              ? AppLoginDtoPlatform.android
              : AppLoginDtoPlatform.ios,
        ),
      );
      await _session.save(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
      return const Result.ok(null);
    } on DioException catch (error) {
      return Result.failure(_loginFailure(error));
    }
  }

  /// Who is logged in, this phone and their units.
  Future<Result<AppProfileDto, AuthFailure>> profile() async {
    try {
      return Result.ok(await _api.appAuth.appAuthMe());
    } on DioException catch (error) {
      return Result.failure(
        _isOffline(error) ? AuthFailure.offline : AuthFailure.unknown,
      );
    }
  }

  /// Revokes the session on the server (best effort) and forgets it here. The
  /// phone stays bound to the account.
  Future<void> logout() async {
    final refreshToken = await _session.refreshToken;
    if (refreshToken != null) {
      try {
        await _api.appAuth.appAuthLogout(
          body: AppLogoutDto(refreshToken: refreshToken),
        );
      } on DioException {
        // Offline or already revoked: the local session ends anyway.
      }
    }
    await _session.clear(SignedOutReason.none);
  }

  AuthFailure _loginFailure(DioException error) {
    if (_isOffline(error)) return AuthFailure.offline;
    return switch (error.response?.statusCode) {
      // INVALID_PHONE, or a number the validation rejects.
      400 => AuthFailure.invalidPhone,
      401 => AuthFailure.notRegistered,
      409 => AuthFailure.deviceMismatch,
      429 => AuthFailure.tooManyAttempts,
      _ => AuthFailure.unknown,
    };
  }

  bool _isOffline(DioException error) => switch (error.type) {
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.sendTimeout => true,
    _ => false,
  };
}
