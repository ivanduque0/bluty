import 'package:bluty/api/generated/bluty_api.dart';
import 'package:bluty/api/generated/clients/app_auth_client.dart';
import 'package:bluty/api/generated/models/app_login_dto.dart';
import 'package:bluty/api/generated/models/app_login_dto_platform.dart';
import 'package:bluty/api/generated/models/app_logout_dto.dart';
import 'package:bluty/api/generated/models/app_session_tokens_dto.dart';
import 'package:bluty/core/result.dart';
import 'package:bluty/features/auth/data/api_auth_repository.dart';
import 'package:bluty/features/auth/data/device_identity.dart';
import 'package:bluty/features/auth/data/session_store.dart';
import 'package:bluty/features/auth/domain/auth_failure.dart';
import 'package:bluty/features/auth/domain/signed_out_reason.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements BlutyApi;

class _MockAuthClient extends Mock implements AppAuthClient;

class _MockSessionStore extends Mock implements SessionStore;

class _MockDeviceIdentity extends Mock implements DeviceIdentity;

DioException _status(int status) {
  final request = RequestOptions(path: '/app/auth/login');
  return DioException.badResponse(
    statusCode: status,
    requestOptions: request,
    response: Response(requestOptions: request, statusCode: status),
  );
}

void main() {
  late _MockAuthClient client;
  late _MockSessionStore session;
  late ApiAuthRepository repository;

  setUpAll(() {
    registerFallbackValue(
      const AppLoginDto(
        phone: '',
        deviceIdentifier: '',
        platform: AppLoginDtoPlatform.android,
      ),
    );
    registerFallbackValue(const AppLogoutDto(refreshToken: ''));
    registerFallbackValue(SignedOutReason.none);
  });

  setUp(() {
    client = _MockAuthClient();
    session = _MockSessionStore();
    final api = _MockApi();
    when(() => api.appAuth).thenReturn(client);
    final device = _MockDeviceIdentity();
    when(() => device.identifier).thenAnswer((_) async => 'device-1');
    when(() => device.name).thenAnswer((_) async => 'Pixel 8');
    when(() => device.platform).thenReturn('android');
    when(
      () => session.save(
        accessToken: any(named: 'accessToken'),
        refreshToken: any(named: 'refreshToken'),
      ),
    ).thenAnswer((_) async {});
    when(() => session.clear(any())).thenAnswer((_) async {});
    repository = ApiAuthRepository(api, session, device);
  });

  group('login', () {
    test('binds this phone and stores the session', () async {
      when(() => client.appAuthLogin(body: any(named: 'body'))).thenAnswer(
        (_) async => const AppSessionTokensDto(
          accessToken: 'access',
          expiresIn: 900,
          refreshToken: 'refresh',
        ),
      );

      final result = await repository.login(' +584121234567 ');

      expect(result, isA<Ok<void, AuthFailure>>());
      final body =
          verify(() => client.appAuthLogin(body: captureAny(named: 'body')))
                  .captured
                  .single
              as AppLoginDto;
      expect(body.phone, '+584121234567');
      expect(body.deviceIdentifier, 'device-1');
      expect(body.deviceName, 'Pixel 8');
      expect(body.platform, AppLoginDtoPlatform.android);
      verify(() => session.save(accessToken: 'access', refreshToken: 'refresh'))
          .called(1);
    });

    for (final (status, failure) in [
      (400, AuthFailure.invalidPhone),
      (401, AuthFailure.notRegistered),
      (409, AuthFailure.deviceMismatch),
      (429, AuthFailure.tooManyAttempts),
      (500, AuthFailure.unknown),
    ]) {
      test('explains a $status as ${failure.name}', () async {
        when(() => client.appAuthLogin(body: any(named: 'body')))
            .thenThrow(_status(status));

        expect(
          await repository.login('+584121234567'),
          Result<void, AuthFailure>.failure(failure),
        );
        verifyNever(
          () => session.save(
            accessToken: any(named: 'accessToken'),
            refreshToken: any(named: 'refreshToken'),
          ),
        );
      });
    }

    test('says when there is no network', () async {
      when(() => client.appAuthLogin(body: any(named: 'body'))).thenThrow(
        DioException.connectionError(
          requestOptions: RequestOptions(),
          reason: 'offline',
        ),
      );

      expect(
        await repository.login('+584121234567'),
        const Result<void, AuthFailure>.failure(AuthFailure.offline),
      );
    });
  });

  group('logout', () {
    test('revokes the session on the server and forgets it', () async {
      when(() => session.refreshToken).thenAnswer((_) async => 'refresh');
      when(() => client.appAuthLogout(body: any(named: 'body')))
          .thenAnswer((_) async {});

      await repository.logout();

      verify(
        () => client.appAuthLogout(
          body: const AppLogoutDto(refreshToken: 'refresh'),
        ),
      ).called(1);
      verify(() => session.clear(SignedOutReason.none)).called(1);
    });

    test('forgets the session even when the server is unreachable', () async {
      when(() => session.refreshToken).thenAnswer((_) async => 'refresh');
      when(() => client.appAuthLogout(body: any(named: 'body')))
          .thenThrow(_status(503));

      await repository.logout();

      verify(() => session.clear(SignedOutReason.none)).called(1);
    });
  });

  group('signOut', () {
    test(
      'forgets the session here, with why, without asking the server',
      () async {
        await repository.signOut(SignedOutReason.deviceReleased);

        verify(() => session.clear(SignedOutReason.deviceReleased)).called(1);
        verifyNever(() => client.appAuthLogout(body: any(named: 'body')));
      },
    );
  });
}
