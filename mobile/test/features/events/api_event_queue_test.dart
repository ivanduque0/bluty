import 'dart:async';

import 'package:bluty/api/generated/bluty_api.dart';
import 'package:bluty/api/generated/clients/app_access_events_client.dart';
import 'package:bluty/api/generated/models/event_report_result_dto.dart';
import 'package:bluty/api/generated/models/event_report_result_dto_reason.dart';
import 'package:bluty/api/generated/models/event_report_result_dto_status.dart';
import 'package:bluty/api/generated/models/report_events_dto.dart';
import 'package:bluty/api/generated/models/report_events_response_dto.dart';
import 'package:bluty/api/generated/models/reported_event_dto_direction.dart';
import 'package:bluty/api/generated/models/reported_event_dto_reason.dart';
import 'package:bluty/api/generated/models/reported_event_dto_result.dart';
import 'package:bluty/core/database/app_database.dart';
import 'package:bluty/features/auth/data/device_identity.dart';
import 'package:bluty/features/events/data/api_event_queue.dart';
import 'package:bluty/features/events/domain/access_attempt.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart';

class _MockApi extends Mock implements BlutyApi;

class _MockEventsClient extends Mock implements AppAccessEventsClient;

class _MockDevice extends Mock implements DeviceIdentity;

/// To the millisecond, as the command and the API carry it.
final DateTime _at = DateTime.fromMillisecondsSinceEpoch(
  DateTime.now().subtract(const Duration(hours: 1)).millisecondsSinceEpoch,
  isUtc: true,
);

AccessAttempt _attempt(
  String eventId, {
  AttemptResult result = AttemptResult.denied,
  AttemptReason? reason = AttemptReason.outsideSchedule,
  DateTime? occurredAt,
  String gateName = 'Portón vehicular',
}) => AccessAttempt(
  eventId: eventId,
  gateId: 'g-car',
  membershipId: 'm1',
  direction: OpenDirection.exit,
  result: result,
  reason: reason,
  occurredAt: occurredAt ?? _at,
  gateName: gateName,
  unitLabel: 'Apto 301',
  contractName: 'Torres del Parque',
);

EventReportResultDto _result(
  String eventId,
  EventReportResultDtoStatus status, {
  EventReportResultDtoReason? reason,
}) => EventReportResultDto(eventId: eventId, status: status, reason: reason);

DioException _status(int code) {
  final request = RequestOptions(path: '/app/events/batch');
  return DioException.badResponse(
    statusCode: code,
    requestOptions: request,
    response: Response<Object?>(requestOptions: request, statusCode: code),
  );
}

void main() {
  late AppDatabase db;
  late _MockApi api;
  late _MockEventsClient client;
  late _MockDevice device;
  late ApiEventQueue queue;

  /// Each batch sent, as the API got it.
  late List<ReportEventsDto> sent;

  Future<void> signedIn(String userId) async {
    await db.delete(db.users).go();
    await db
        .into(db.users)
        .insert(
          UsersCompanion.insert(
            id: userId,
            fullName: 'María Pérez',
            phone: '+584121234567',
          ),
        );
  }

  setUpAll(() => registerFallbackValue(const ReportEventsDto(events: [])));

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    api = _MockApi();
    client = _MockEventsClient();
    device = _MockDevice();
    sent = [];
    when(() => api.appAccessEvents).thenReturn(client);
    when(() => device.identifier).thenAnswer((_) async => 'phone-1');
    queue = ApiEventQueue(
      api,
      device,
      db,
      Talker(settings: TalkerSettings(useConsoleLogs: false)),
    );
    await signedIn('u1');
  });

  tearDown(() => db.close());

  /// The API answers each event with [status].
  void answerAll(EventReportResultDtoStatus status) {
    when(
      () => client.appEventsBatch(
        xDeviceIdentifier: any(named: 'xDeviceIdentifier'),
        body: any(named: 'body'),
      ),
    ).thenAnswer((invocation) async {
      final body = invocation.namedArguments[#body] as ReportEventsDto;
      sent.add(body);
      return ReportEventsResponseDto(
        results: [for (final e in body.events) _result(e.eventId, status)],
      );
    });
  }

  Future<List<String>> waiting() async => [
    for (final row in await db.select(db.pendingEvents).get()) row.id,
  ];

  group('record', () {
    test(
      'keeps the attempt with who made it and the names as they were',
      () async {
        await queue.record(_attempt('e1'));

        final row = await db.select(db.pendingEvents).getSingle();
        expect(row.id, 'e1');
        expect(row.userId, 'u1');
        expect((row.gateId, row.membershipId), ('g-car', 'm1'));
        expect(
          (row.direction, row.result, row.reason),
          ('exit', 'denied', 'outside_schedule'),
        );
        expect(row.occurredAtMs, _at.millisecondsSinceEpoch);
        expect(
          (row.userFullName, row.userPhone, row.unitLabel, row.contractName),
          ('María Pérez', '+584121234567', 'Apto 301', 'Torres del Parque'),
        );
        expect(row.gateName, 'Portón vehicular');
      },
    );

    test('every reason is stored as the API spells it', () async {
      const spelled = {
        AttemptReason.syncExpired: 'sync_expired',
        AttemptReason.membershipSuspended: 'membership_suspended',
        AttemptReason.serviceRestricted: 'service_restricted',
        AttemptReason.gateRestricted: 'gate_restricted',
        AttemptReason.invalidRole: 'invalid_role',
        AttemptReason.invalidScheduleMode: 'invalid_schedule_mode',
        AttemptReason.unknownTimeZone: 'unknown_time_zone',
        AttemptReason.outsideSchedule: 'outside_schedule',
        AttemptReason.notInSyncedData: 'not_in_synced_data',
        AttemptReason.bluetoothFailed: 'ble_connection_failed',
        AttemptReason.timeout: 'timeout',
        AttemptReason.controllerRejected: 'controller_rejected',
        AttemptReason.missingKey: 'missing_key',
        AttemptReason.invalidKey: 'invalid_key',
        AttemptReason.actuatorUnreachable: 'actuator_unreachable',
        AttemptReason.actuatorRejected: 'actuator_rejected',
      };
      expect(spelled.keys, containsAll(AttemptReason.values));

      for (final MapEntry(key: reason, value: wire) in spelled.entries) {
        await queue.record(_attempt(reason.name, reason: reason));
        final row = await (db.select(
          db.pendingEvents,
        )..where((r) => r.id.equals(reason.name))).getSingle();
        expect(row.reason, wire, reason: reason.name);
      }
    });

    test('a granted attempt has no reason', () async {
      await queue.record(
        _attempt('e1', result: AttemptResult.granted, reason: null),
      );

      final row = await db.select(db.pendingEvents).getSingle();
      expect((row.result, row.reason), ('granted', null));
    });

    test('names longer than the API takes are cut', () async {
      await queue.record(_attempt('e1', gateName: 'P' * 70));

      final row = await db.select(db.pendingEvents).getSingle();
      expect(row.gateName, 'P' * 60);
    });

    test(
      'without anybody synced, nothing is kept and nothing throws',
      () async {
        await db.delete(db.users).go();

        await queue.record(_attempt('e1'));

        expect(await waiting(), isEmpty);
      },
    );
  });

  group('upload', () {
    test('sends what is waiting with this phone, as it was recorded', () async {
      answerAll(EventReportResultDtoStatus.stored);
      await queue.record(_attempt('e1'));

      await queue.upload();

      final header = verify(
        () => client.appEventsBatch(
          xDeviceIdentifier: captureAny(named: 'xDeviceIdentifier'),
          body: any(named: 'body'),
        ),
      ).captured.single;
      expect(header, 'phone-1');
      final event = sent.single.events.single;
      expect(
        (event.eventId, event.gateId, event.membershipId),
        ('e1', 'g-car', 'm1'),
      );
      expect(event.direction, ReportedEventDtoDirection.exit);
      expect(event.result, ReportedEventDtoResult.denied);
      expect(event.reason, ReportedEventDtoReason.outsideSchedule);
      expect(event.occurredAt, _at);
      expect(event.occurredAt.isUtc, isTrue);
      expect(
        (
          event.snapshot.userFullName,
          event.snapshot.userPhone,
          event.snapshot.unitLabel,
          event.snapshot.contractName,
          event.snapshot.gateName,
        ),
        (
          'María Pérez',
          '+584121234567',
          'Apto 301',
          'Torres del Parque',
          'Portón vehicular',
        ),
      );
    });

    test('stored, duplicate and rejected leave the queue', () async {
      when(
        () => client.appEventsBatch(
          xDeviceIdentifier: any(named: 'xDeviceIdentifier'),
          body: any(named: 'body'),
        ),
      ).thenAnswer(
        (_) async => ReportEventsResponseDto(
          results: [
            _result('e1', EventReportResultDtoStatus.stored),
            _result('e2', EventReportResultDtoStatus.duplicate),
            _result(
              'e3',
              EventReportResultDtoStatus.rejected,
              reason: EventReportResultDtoReason.membershipNotFound,
            ),
          ],
        ),
      );
      for (final id in ['e1', 'e2', 'e3', 'e4']) {
        await queue.record(_attempt(id));
      }

      await queue.upload();

      // e4 had no answer: it stays for the next time.
      expect(await waiting(), ['e4']);
    });

    test('offline, or any other failure: everything waits', () async {
      when(
        () => client.appEventsBatch(
          xDeviceIdentifier: any(named: 'xDeviceIdentifier'),
          body: any(named: 'body'),
        ),
      ).thenThrow(
        DioException.connectionError(
          requestOptions: RequestOptions(),
          reason: 'offline',
        ),
      );
      await queue.record(_attempt('e1'));

      await queue.upload();
      when(
        () => client.appEventsBatch(
          xDeviceIdentifier: any(named: 'xDeviceIdentifier'),
          body: any(named: 'body'),
        ),
      ).thenThrow(_status(409));
      await queue.upload();

      expect(await waiting(), ['e1']);
    });

    test("only the person logged in: another person's attempts wait", () async {
      answerAll(EventReportResultDtoStatus.stored);
      await queue.record(_attempt('theirs'));
      await signedIn('u2');
      await queue.record(_attempt('mine'));

      await queue.upload();

      expect(sent.single.events.map((e) => e.eventId), ['mine']);
      expect(await waiting(), ['theirs']);
    });

    test('without anybody logged in, nothing is sent', () async {
      answerAll(EventReportResultDtoStatus.stored);
      await queue.record(_attempt('e1'));
      await db.delete(db.users).go();

      await queue.upload();

      expect(sent, isEmpty);
      expect(await waiting(), ['e1']);
    });

    test('in batches of 100, oldest first', () async {
      answerAll(EventReportResultDtoStatus.stored);
      for (var i = 0; i < 150; i++) {
        await queue.record(
          _attempt(
            'e${i.toString().padLeft(3, '0')}',
            occurredAt: _at.subtract(Duration(minutes: 150 - i)),
          ),
        );
      }

      await queue.upload();

      expect(sent.map((batch) => batch.events.length), [100, 50]);
      expect(sent.first.events.first.eventId, 'e000');
      expect(sent.last.events.last.eventId, 'e149');
      expect(await waiting(), isEmpty);
    });

    test("an event the API can't read doesn't hold the others", () async {
      when(
        () => client.appEventsBatch(
          xDeviceIdentifier: any(named: 'xDeviceIdentifier'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((invocation) async {
        final body = invocation.namedArguments[#body] as ReportEventsDto;
        sent.add(body);
        if (body.events.any((e) => e.eventId == 'bad')) throw _status(400);
        return ReportEventsResponseDto(
          results: [
            for (final e in body.events)
              _result(e.eventId, EventReportResultDtoStatus.stored),
          ],
        );
      });
      await queue.record(_attempt('e1', occurredAt: _at));
      await queue.record(
        _attempt('bad', occurredAt: _at.add(const Duration(seconds: 1))),
      );
      await queue.record(
        _attempt('e3', occurredAt: _at.add(const Duration(seconds: 2))),
      );

      await queue.upload();

      // The batch, then each alone; the one refused alone is dropped.
      expect(sent.map((b) => b.events.map((e) => e.eventId).toList()), [
        ['e1', 'bad', 'e3'],
        ['e1'],
        ['bad'],
        ['e3'],
      ]);
      expect(await waiting(), isEmpty);
    });

    test(
      "an answer the app doesn't know keeps the event, without looping",
      () async {
        answerAll(EventReportResultDtoStatus.$unknown);
        await queue.record(_attempt('e1'));

        await queue.upload();

        expect(sent, hasLength(1));
        expect(await waiting(), ['e1']);
      },
    );

    test('attempts older than the API takes are dropped, not sent', () async {
      answerAll(EventReportResultDtoStatus.stored);
      await queue.record(
        _attempt('old', occurredAt: _at.subtract(const Duration(days: 31))),
      );
      await queue.record(_attempt('new'));

      await queue.upload();

      expect(sent.single.events.map((e) => e.eventId), ['new']);
      expect(await waiting(), isEmpty);
    });

    test('asked while sending: sends again after, with what was recorded '
        'meanwhile', () async {
      final first = Completer<void>();
      var calls = 0;
      when(
        () => client.appEventsBatch(
          xDeviceIdentifier: any(named: 'xDeviceIdentifier'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((invocation) async {
        final body = invocation.namedArguments[#body] as ReportEventsDto;
        sent.add(body);
        if (calls++ == 0) await first.future;
        return ReportEventsResponseDto(
          results: [
            for (final e in body.events)
              _result(e.eventId, EventReportResultDtoStatus.stored),
          ],
        );
      });
      await queue.record(_attempt('e1'));

      final running = queue.upload();
      await pumpEventQueue();
      await queue.record(_attempt('e2'));
      final again = queue.upload();
      first.complete();
      await Future.wait<void>([running, again]);

      expect(sent.map((b) => b.events.map((e) => e.eventId).toList()), [
        ['e1'],
        ['e2'],
      ]);
      expect(await waiting(), isEmpty);
    });

    test('asked while sending: a pass that got nothing out still runs again '
        'for what was recorded meanwhile', () async {
      final first = Completer<void>();
      var calls = 0;
      when(
        () => client.appEventsBatch(
          xDeviceIdentifier: any(named: 'xDeviceIdentifier'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((invocation) async {
        final body = invocation.namedArguments[#body] as ReportEventsDto;
        sent.add(body);
        if (calls++ == 0) await first.future;
        // Nothing leaves on the first pass, so only running again sends e2.
        return ReportEventsResponseDto(
          results: [
            for (final e in body.events)
              _result(
                e.eventId,
                calls == 1
                    ? EventReportResultDtoStatus.$unknown
                    : EventReportResultDtoStatus.stored,
              ),
          ],
        );
      });
      await queue.record(_attempt('e1'));

      final running = queue.upload();
      await pumpEventQueue();
      await queue.record(
        _attempt('e2', occurredAt: _at.add(const Duration(seconds: 1))),
      );
      final again = queue.upload();
      first.complete();
      await Future.wait<void>([running, again]);

      expect(sent.map((b) => b.events.map((e) => e.eventId).toList()), [
        ['e1'],
        ['e1', 'e2'],
      ]);
      expect(await waiting(), isEmpty);
    });
  });
}
