import 'package:bluty/api/generated/bluty_api.dart';
import 'package:bluty/api/generated/clients/app_access_events_client.dart';
import 'package:bluty/api/generated/models/access_event_dto.dart';
import 'package:bluty/api/generated/models/access_event_dto_channel.dart';
import 'package:bluty/api/generated/models/access_event_dto_direction.dart';
import 'package:bluty/api/generated/models/access_event_dto_result.dart';
import 'package:bluty/api/generated/models/direction.dart' as api;
import 'package:bluty/api/generated/models/event_page_dto.dart';
import 'package:bluty/api/generated/models/event_snapshot_dto.dart';
import 'package:bluty/api/generated/models/result.dart' as api;
import 'package:bluty/core/result.dart';
import 'package:bluty/features/unit/data/api_unit_repository.dart';
import 'package:bluty/features/unit/domain/unit_access.dart';
import 'package:bluty/features/unit/domain/unit_failure.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements BlutyApi;

class _MockEventsClient extends Mock implements AppAccessEventsClient;

AccessEventDto _event({
  String id = 'e1',
  AccessEventDtoResult result = AccessEventDtoResult.granted,
  AccessEventDtoDirection? direction = AccessEventDtoDirection.entry,
  AccessEventDtoChannel channel = AccessEventDtoChannel.ble,
  String? reason,
}) => AccessEventDto(
  channel: channel,
  direction: direction,
  result: result,
  id: id,
  gateId: 'g1',
  membershipId: 'm3',
  reason: reason,
  occurredAt: DateTime.utc(2026, 10, 19, 22, 42),
  receivedAt: DateTime.utc(2026, 10, 19, 22, 43),
  reportedByApp: true,
  reportedByDevice: false,
  snapshotFromApp: true,
  snapshot: const EventSnapshotDto(
    userFullName: 'Luisa Rojas',
    userPhone: '+584243001122',
    unitLabel: 'Apto 301',
    contractName: 'Torres del Parque',
    gateName: 'Portón vehicular',
  ),
);

DioException _status(int code) => DioException.badResponse(
  statusCode: code,
  requestOptions: RequestOptions(),
  response: Response(requestOptions: RequestOptions(), statusCode: code),
);

void main() {
  late _MockEventsClient events;
  late ApiUnitRepository repository;

  setUp(() {
    events = _MockEventsClient();
    final api = _MockApi();
    when(() => api.appAccessEvents).thenReturn(events);
    repository = ApiUnitRepository(api);
  });

  void answer(EventPageDto page) => when(
    () => events.appUnitEventsList(
      contractId: any(named: 'contractId'),
      unitId: any(named: 'unitId'),
      result: any(named: 'result'),
      direction: any(named: 'direction'),
      cursor: any(named: 'cursor'),
      limit: any(named: 'limit'),
      gateId: any(named: 'gateId'),
      membershipId: any(named: 'membershipId'),
      from: any(named: 'from'),
      to: any(named: 'to'),
      search: any(named: 'search'),
    ),
  ).thenAnswer((_) async => page);

  test('reads a page of the log: who, where, which way, how and why', () async {
    answer(
      EventPageDto(
        items: [
          _event(),
          _event(
            id: 'e2',
            result: AccessEventDtoResult.denied,
            direction: null,
            channel: AccessEventDtoChannel.remote,
            reason: 'outside_schedule',
          ),
          _event(
            id: 'e3',
            result: AccessEventDtoResult.failed,
            reason: 'something_new',
          ),
        ],
        nextCursor: 'next',
      ),
    );

    final result = await repository.accesses(contractId: 'c1', unitId: 'un1');

    final page = (result as Ok<AccessPage, UnitFailure>).value;
    expect(page.nextCursor, 'next');
    expect(
      page.items.first,
      UnitAccess(
        id: 'e1',
        personName: 'Luisa Rojas',
        phone: '+584243001122',
        gateName: 'Portón vehicular',
        direction: AccessDirection.entry,
        channel: AccessChannel.bluetooth,
        result: AccessResult.granted,
        reason: null,
        occurredAt: DateTime.utc(2026, 10, 19, 22, 42),
      ),
    );
    expect(
      [
        for (final a in page.items)
          (a.result, a.direction, a.channel, a.reason),
      ],
      [
        (
          AccessResult.granted,
          AccessDirection.entry,
          AccessChannel.bluetooth,
          null,
        ),
        (
          AccessResult.denied,
          null,
          AccessChannel.internet,
          AccessReason.outsideSchedule,
        ),
        (
          AccessResult.failed,
          AccessDirection.entry,
          AccessChannel.bluetooth,
          null,
        ),
      ],
    );
  });

  test('sends the filters: whole local days (the last one included), the '
      'search only from 2 characters, and the next page', () async {
    answer(const EventPageDto(items: [], nextCursor: null));

    await repository.accesses(
      contractId: 'c1',
      unitId: 'un1',
      filters: AccessFilters(
        fromDay: DateTime(2026, 10, 1, 15),
        toDay: DateTime(2026, 10, 15, 9),
        direction: AccessDirection.exit,
        result: AccessResult.denied,
        gateId: 'g1',
        search: '  Lu ',
      ),
      cursor: 'next',
    );

    verify(
      () => events.appUnitEventsList(
        contractId: 'c1',
        unitId: 'un1',
        result: api.Result.denied,
        direction: api.Direction.exit,
        cursor: 'next',
        limit: 30,
        gateId: 'g1',
        // In UTC: the client sends them without an offset, and the backend
        // would read a local time as its own.
        from: DateTime(2026, 10).toUtc(),
        to: DateTime(2026, 10, 16).toUtc(),
        search: 'Lu',
      ),
    ).called(1);
  });

  test('knows every reason the backend and the app report', () async {
    const reasons = {
      'gate_not_in_contract': AccessReason.gateNotInContract,
      'membership_deleted': AccessReason.membershipDeleted,
      'membership_suspended': AccessReason.membershipSuspended,
      'membership_not_yet_valid': AccessReason.membershipNotYetValid,
      'membership_expired': AccessReason.membershipExpired,
      'invalid_channel': AccessReason.invalidChannel,
      'service_restricted': AccessReason.serviceRestricted,
      'gate_restricted': AccessReason.gateRestricted,
      'invalid_role': AccessReason.invalidRole,
      'invalid_schedule_mode': AccessReason.invalidScheduleMode,
      'outside_schedule': AccessReason.outsideSchedule,
      'sync_expired': AccessReason.syncExpired,
      'ble_connection_failed': AccessReason.bluetoothFailed,
      'controller_rejected': AccessReason.controllerRejected,
      'timeout': AccessReason.timeout,
      'unknown_time_zone': AccessReason.unknownTimeZone,
      'not_in_synced_data': AccessReason.notInSyncedData,
      'missing_key': AccessReason.missingKey,
      'invalid_key': AccessReason.invalidKey,
      'actuator_unreachable': AccessReason.actuatorUnreachable,
      'actuator_rejected': AccessReason.actuatorRejected,
    };
    answer(
      EventPageDto(
        items: [
          for (final reason in reasons.keys)
            _event(
              id: reason,
              result: AccessEventDtoResult.denied,
              reason: reason,
            ),
        ],
        nextCursor: null,
      ),
    );

    final result = await repository.accesses(contractId: 'c1', unitId: 'un1');

    expect([
      for (final a in (result as Ok<AccessPage, UnitFailure>).value.items)
        a.reason,
    ], reasons.values.toList());
  });

  test(
    'a search longer than the backend takes is cut to 60 characters',
    () async {
      answer(const EventPageDto(items: [], nextCursor: null));

      await repository.accesses(
        contractId: 'c1',
        unitId: 'un1',
        filters: AccessFilters(search: 'a' * 70),
      );

      verify(
        () => events.appUnitEventsList(
          contractId: 'c1',
          unitId: 'un1',
          limit: 30,
          search: 'a' * 60,
        ),
      ).called(1);
    },
  );

  test('without filters sends none; a 1-character search is none', () async {
    answer(const EventPageDto(items: [], nextCursor: null));

    await repository.accesses(
      contractId: 'c1',
      unitId: 'un1',
      filters: const AccessFilters(search: ' L '),
    );

    verify(
      () =>
          events.appUnitEventsList(contractId: 'c1', unitId: 'un1', limit: 30),
    ).called(1);
  });

  test('says when offline or no longer a primary of the unit', () async {
    for (final (error, failure) in [
      (
        DioException.connectionError(
          requestOptions: RequestOptions(),
          reason: 'offline',
        ),
        UnitFailure.offline,
      ),
      (_status(403), UnitFailure.notAllowed),
      (_status(500), UnitFailure.unknown),
    ]) {
      when(
        () => events.appUnitEventsList(
          contractId: 'c1',
          unitId: 'un1',
          limit: 30,
        ),
      ).thenThrow(error);

      expect(
        await repository.accesses(contractId: 'c1', unitId: 'un1'),
        Result<AccessPage, UnitFailure>.failure(failure),
      );
    }
  });
}
