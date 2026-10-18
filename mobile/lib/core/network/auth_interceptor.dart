import 'package:bluty/core/config/app_config.dart';
import 'package:bluty/features/auth/data/device_identity.dart';
import 'package:bluty/features/auth/data/session_store.dart';
import 'package:bluty/features/auth/domain/signed_out_reason.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// Adds the access token to every request and renews it when the API says it
/// expired. Queued: requests that arrive while renewing wait for the new token
/// instead of each renewing on its own (the refresh token is single use).
@lazySingleton
class AuthInterceptor extends QueuedInterceptor {
  /// Renewing uses its own client, without this interceptor: it can't go
  /// through itself. Tests pass one with a fake HTTP adapter.
  AuthInterceptor(
    this._session,
    this._device,
    AppConfig config, {
    @ignoreParam Dio? refreshClient,
  }) : _refreshClient =
           refreshClient ?? Dio(BaseOptions(baseUrl: config.apiUrl));

  final SessionStore _session;
  final DeviceIdentity _device;
  final Dio _refreshClient;

  static const _retried = 'auth_retried';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _session.accessToken;
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final isAuthCall = options.path.startsWith('/app/auth/');
    if (err.response?.statusCode != 401 ||
        isAuthCall ||
        options.extra[_retried] == true) {
      return handler.next(err);
    }

    // Requests queued behind a renewal failed with the old token: the new one
    // is already stored, so they only need a retry (the refresh token is
    // single use, renewing again would be wasted).
    final current = await _session.accessToken;
    final sentWithOldToken =
        current != null &&
        options.headers['Authorization'] != 'Bearer $current';
    if (!sentWithOldToken && !await _renew()) return handler.next(err);

    // Once more, with the new token.
    options.extra[_retried] = true;
    options.headers['Authorization'] = 'Bearer ${await _session.accessToken}';
    try {
      handler.resolve(await _refreshClient.fetch<dynamic>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  /// Exchanges the refresh token for a new session. When that's impossible, the
  /// session ends, telling the app why (released phone, no units left,
  /// expired).
  Future<bool> _renew() async {
    final refreshToken = await _session.refreshToken;
    if (refreshToken == null) return false;
    try {
      final response = await _refreshClient.post<Map<String, dynamic>>(
        '/app/auth/refresh',
        data: {
          'refreshToken': refreshToken,
          'deviceIdentifier': await _device.identifier,
        },
      );
      final body = response.data!;
      await _session.save(
        accessToken: body['accessToken'] as String,
        refreshToken: body['refreshToken'] as String,
      );
      return true;
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == 409) {
        await _session.clear(SignedOutReason.deviceReleased);
      } else if (status == 401) {
        final code = (error.response?.data as Map?)?['code'];
        await _session.clear(
          code == 'NOT_REGISTERED'
              ? SignedOutReason.notRegistered
              : SignedOutReason.expired,
        );
      }
      // No network: keep the session and let the call fail; it can be retried.
      return false;
    }
  }
}
