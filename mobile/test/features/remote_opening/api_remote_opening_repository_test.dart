import 'package:bluty/core/result.dart';
import 'package:bluty/features/auth/data/device_identity.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/remote_opening/data/api_remote_opening_repository.dart';
import 'package:bluty/features/remote_opening/domain/remote_opening.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart';

import '../../helpers/fake_http_adapter.dart';

class _MockDevice extends Mock implements DeviceIdentity;

const _command = RemoteOpeningCommand(
  gateId: 'g-car',
  membershipId: 'm1',
  direction: OpenDirection.exit,
  eventId: '6f1d2c3b-4a5e-4f60-8172-9a0b1c2d3e4f',
);

const _path = '/app/gates/g-car/open';

void main() {
  late FakeHttpAdapter http;
  late Dio dio;
  late ApiRemoteOpeningRepository repository;

  setUp(() {
    http = FakeHttpAdapter(
      (_) => (
        200,
        {'eventId': _command.eventId, 'result': 'granted', 'reason': null},
      ),
    );
    dio = Dio(
      BaseOptions(
        baseUrl: 'https://api.test',
        receiveTimeout: const Duration(seconds: 15),
      ),
    )..httpClientAdapter = http;
    final device = _MockDevice();
    when(() => device.identifier).thenAnswer((_) async => 'phone-1');
    repository = ApiRemoteOpeningRepository(
      dio,
      device,
      Talker(settings: TalkerSettings(useConsoleLogs: false)),
    );
  });

  Future<Result<RemoteOpeningOutcome, RemoteOpeningFailure>> open() =>
      repository.open(_command);

  void answer(int status, Object? body) => http.respond = (_) => (status, body);

  test("sends the attempt with the phone's identifier", () async {
    await open();

    final request = http.to(_path).single;
    expect(request.method, 'POST');
    expect(request.headers['X-Device-Identifier'], 'phone-1');
    expect(request.data, {
      'direction': 'exit',
      'eventId': _command.eventId,
      'membershipId': 'm1',
    });
  });

  test("waits longer than the server's 15 s, for this call only", () async {
    await open();

    expect(http.to(_path).single.receiveTimeout, const Duration(seconds: 25));
    expect(dio.options.receiveTimeout, const Duration(seconds: 15));
  });

  group('200', () {
    test('granted: opened', () async {
      expect(
        await open(),
        const Result<RemoteOpeningOutcome, RemoteOpeningFailure>.ok(
          RemoteOpeningOutcome.opened(),
        ),
      );
    });

    test("denied, with the rule's reason", () async {
      answer(200, {
        'eventId': _command.eventId,
        'result': 'denied',
        'reason': 'membership_expired',
      });

      expect(
        await open(),
        const Result<RemoteOpeningOutcome, RemoteOpeningFailure>.ok(
          RemoteOpeningOutcome.denied(RemoteDenialReason.membershipExpired),
        ),
      );
    });

    test('failed, with the reason', () async {
      answer(200, {
        'eventId': _command.eventId,
        'result': 'failed',
        'reason': 'controller_offline',
      });

      expect(
        await open(),
        const Result<RemoteOpeningOutcome, RemoteOpeningFailure>.ok(
          RemoteOpeningOutcome.failed(RemoteFailureReason.controllerOffline),
        ),
      );
    });

    test("a result this version doesn't know: unknown", () async {
      answer(200, {
        'eventId': _command.eventId,
        'result': 'teleported',
        'reason': null,
      });

      expect(
        await open(),
        const Result<RemoteOpeningOutcome, RemoteOpeningFailure>.ok(
          RemoteOpeningOutcome.unknown(),
        ),
      );
    });
  });

  group('errors', () {
    Map<String, Object> body(int status, String code) => {
      'statusCode': status,
      'code': code,
      'message': 'm',
    };

    final cases = <String, ((int, Object?), RemoteOpeningFailure)>{
      '404 MEMBERSHIP_NOT_FOUND': (
        (404, body(404, 'MEMBERSHIP_NOT_FOUND')),
        RemoteOpeningFailure.membershipNotFound,
      ),
      '404 GATE_NOT_FOUND': (
        (404, body(404, 'GATE_NOT_FOUND')),
        RemoteOpeningFailure.gateNotFound,
      ),
      '409 DEVICE_MISMATCH': (
        (409, body(409, 'DEVICE_MISMATCH')),
        RemoteOpeningFailure.deviceMismatch,
      ),
      '409 EVENT_ID_TAKEN': (
        (409, body(409, 'EVENT_ID_TAKEN')),
        RemoteOpeningFailure.eventIdTaken,
      ),
      '429': (
        (429, {'statusCode': 429, 'message': 'Too Many Requests'}),
        RemoteOpeningFailure.tooManyAttempts,
      ),
      '400': (
        (400, {'statusCode': 400, 'message': 'Bad Request'}),
        RemoteOpeningFailure.unexpected,
      ),
      '404 without a known code': (
        (404, {'statusCode': 404}),
        RemoteOpeningFailure.unexpected,
      ),
      '500': ((500, null), RemoteOpeningFailure.unexpected),
    };

    for (final MapEntry(key: name, value: (response, failure))
        in cases.entries) {
      test(name, () async {
        answer(response.$1, response.$2);

        expect(
          await open(),
          Result<RemoteOpeningOutcome, RemoteOpeningFailure>.failure(failure),
        );
      });
    }

    test('no network: offline', () async {
      http.respond = offline;

      expect(
        await open(),
        const Result<RemoteOpeningOutcome, RemoteOpeningFailure>.failure(
          RemoteOpeningFailure.offline,
        ),
      );
    });

    test(
      'no answer within the wait: offline (a retry learns the outcome)',
      () async {
        http.respond = (request) => throw DioException.receiveTimeout(
          timeout: const Duration(seconds: 25),
          requestOptions: request,
        );

        expect(
          await open(),
          const Result<RemoteOpeningOutcome, RemoteOpeningFailure>.failure(
            RemoteOpeningFailure.offline,
          ),
        );
      },
    );

    test("an answer it can't read: unexpected", () async {
      answer(200, {'nothing': true});

      expect(
        await open(),
        const Result<RemoteOpeningOutcome, RemoteOpeningFailure>.failure(
          RemoteOpeningFailure.unexpected,
        ),
      );
    });
  });
}
