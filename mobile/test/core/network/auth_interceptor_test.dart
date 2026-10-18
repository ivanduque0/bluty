import 'package:bluty/core/config/app_config.dart';
import 'package:bluty/core/network/auth_interceptor.dart';
import 'package:bluty/features/auth/data/device_identity.dart';
import 'package:bluty/features/auth/data/session_store.dart';
import 'package:bluty/features/auth/domain/signed_out_reason.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_http_adapter.dart';

class _MockDeviceIdentity extends Mock implements DeviceIdentity;

const _baseUrl = 'http://api.test';

void main() {
  late SessionStore session;
  late FakeHttpAdapter adapter;
  late Dio dio;
  late List<SignedOutReason> signedOut;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    session = SessionStore(const FlutterSecureStorage());
    await session.save(accessToken: 'old-access', refreshToken: 'old-refresh');
    signedOut = [];
    session.signedOut.listen(signedOut.add);

    final device = _MockDeviceIdentity();
    when(() => device.identifier).thenAnswer((_) async => 'device-1');

    adapter = FakeHttpAdapter((_) => (200, {}));
    final interceptor = AuthInterceptor(
      session,
      device,
      const AppConfig(flavor: Flavor.dev, apiUrl: _baseUrl),
      refreshClient: Dio(BaseOptions(baseUrl: _baseUrl))
        ..httpClientAdapter = adapter,
    );
    dio = Dio(BaseOptions(baseUrl: _baseUrl))
      ..httpClientAdapter = adapter
      ..interceptors.add(interceptor);
  });

  /// /app/me accepts only the renewed token; /app/auth/refresh answers with
  /// [refresh].
  void api({(int, Object?) Function()? refresh}) {
    adapter.respond = (request) => switch (request.path) {
      '/app/me' =>
        request.headers['Authorization'] == 'Bearer new-access'
            ? (200, {'ok': true})
            : (401, {'code': 'UNAUTHORIZED'}),
      '/app/auth/refresh' =>
        refresh?.call() ??
            (
              200,
              {
                'accessToken': 'new-access',
                'expiresIn': 900,
                'refreshToken': 'new-refresh',
              },
            ),
      _ => (404, null),
    };
  }

  test('adds the access token to every request', () async {
    await dio.get<void>('/app/sync');

    expect(
      adapter.requests.single.headers['Authorization'],
      'Bearer old-access',
    );
  });

  test('renews an expired token, stores it and retries the request', () async {
    api();

    final response = await dio.get<Map<String, dynamic>>('/app/me');

    expect(response.data, {'ok': true});
    expect(adapter.to('/app/auth/refresh').single.data, {
      'refreshToken': 'old-refresh',
      'deviceIdentifier': 'device-1',
    });
    expect(await session.accessToken, 'new-access');
    expect(await session.refreshToken, 'new-refresh');
  });

  test('renews once for requests that expire at the same time', () async {
    api();

    await Future.wait([
      dio.get<void>('/app/me'),
      dio.get<void>('/app/me'),
      dio.get<void>('/app/me'),
    ]);

    // The refresh token is single use: a second renewal would be wasted.
    expect(adapter.to('/app/auth/refresh'), hasLength(1));
  });

  test('never renews for the auth endpoints themselves', () async {
    adapter.respond = (_) => (401, {'code': 'NOT_REGISTERED'});

    await expectLater(
      dio.post<void>('/app/auth/login'),
      throwsA(isA<DioException>()),
    );
    expect(adapter.to('/app/auth/refresh'), isEmpty);
  });

  test(
    'ends the session as released when the phone is no longer bound',
    () async {
      api(refresh: () => (409, {'code': 'DEVICE_MISMATCH'}));

      await expectLater(dio.get<void>('/app/me'), throwsA(isA<DioException>()));
      expect(await session.hasSession, isFalse);
      expect(signedOut, [SignedOutReason.deviceReleased]);
    },
  );

  test(
    'ends the session when the person no longer belongs to a unit',
    () async {
      api(refresh: () => (401, {'code': 'NOT_REGISTERED'}));

      await expectLater(dio.get<void>('/app/me'), throwsA(isA<DioException>()));
      expect(signedOut, [SignedOutReason.notRegistered]);
    },
  );

  test(
    'ends the session as expired when the refresh token is rejected',
    () async {
      api(refresh: () => (401, {'code': 'INVALID_REFRESH_TOKEN'}));

      await expectLater(dio.get<void>('/app/me'), throwsA(isA<DioException>()));
      expect(signedOut, [SignedOutReason.expired]);
    },
  );

  test('keeps the session when renewing fails for lack of network', () async {
    adapter.respond = (request) => request.path == '/app/auth/refresh'
        ? offline(request)
        : (401, {'code': 'UNAUTHORIZED'});

    await expectLater(dio.get<void>('/app/me'), throwsA(isA<DioException>()));
    expect(await session.refreshToken, 'old-refresh');
    expect(signedOut, isEmpty);
  });
}
