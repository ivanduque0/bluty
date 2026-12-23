import 'dart:async';

import 'package:bluty/api/generated/bluty_api.dart';
import 'package:bluty/api/generated/clients/app_auth_client.dart';
import 'package:bluty/api/generated/clients/app_sync_client.dart';
import 'package:bluty/api/generated/models/effective_access_dto.dart';
import 'package:bluty/api/generated/models/gate_access_dto.dart';
import 'package:bluty/api/generated/models/gate_access_dto_restricted_at.dart';
import 'package:bluty/api/generated/models/gate_access_dto_type.dart';
import 'package:bluty/api/generated/models/schedule_window_dto.dart';
import 'package:bluty/api/generated/models/schedule_window_dto_day_of_week.dart';
import 'package:bluty/api/generated/models/service_access_dto.dart';
import 'package:bluty/api/generated/models/service_access_dto_restricted_at.dart';
import 'package:bluty/api/generated/models/service_access_dto_service.dart';
import 'package:bluty/api/generated/models/sync_contract_dto.dart';
import 'package:bluty/api/generated/models/sync_controller_dto.dart';
import 'package:bluty/api/generated/models/sync_membership_dto.dart';
import 'package:bluty/api/generated/models/sync_membership_dto_role.dart';
import 'package:bluty/api/generated/models/sync_membership_dto_schedule_mode.dart';
import 'package:bluty/api/generated/models/sync_response_dto.dart';
import 'package:bluty/api/generated/models/sync_unit_dto.dart';
import 'package:bluty/core/database/app_database.dart';
import 'package:bluty/core/result.dart';
import 'package:bluty/features/auth/data/device_identity.dart';
import 'package:bluty/features/sync/data/api_sync_repository.dart';
import 'package:bluty/features/sync/data/controller_secret_store.dart';
import 'package:bluty/features/sync/domain/sync_failure.dart';
import 'package:bluty/features/sync/domain/sync_validity.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart';

import '../../helpers/fixtures.dart';

class _MockApi extends Mock implements BlutyApi;

class _MockSyncClient extends Mock implements AppSyncClient;

class _MockAuthClient extends Mock implements AppAuthClient;

class _MockDevice extends Mock implements DeviceIdentity;

/// The Keychain / Keystore refuses to save.
class _FailingSecrets extends ControllerSecretStore {
  _FailingSecrets() : super(const FlutterSecureStorage());

  @override
  Future<void> replaceAll(Map<String, String> secrets) =>
      throw PlatformException(code: 'keystore');
}

SyncMembershipDto _membership(
  String id, {
  SyncMembershipDtoRole role = SyncMembershipDtoRole.primary,
  List<ScheduleWindowDto> schedule = const [],
  List<ServiceAccessDto> services = const [],
}) => SyncMembershipDto(
  role: role,
  scheduleMode: schedule.isEmpty
      ? SyncMembershipDtoScheduleMode.always
      : SyncMembershipDtoScheduleMode.scheduled,
  schedule: schedule,
  id: id,
  suspended: false,
  unit: SyncUnitDto(id: 'un-$id', label: 'Apto $id'),
  contract: const SyncContractDto(
    id: 'c1',
    name: 'Torres del Parque',
    timezone: 'America/Caracas',
    maxPrimaryPerUnit: 2,
    maxSecondaryPerUnit: 4,
    maxEmployeePerUnit: 3,
  ),
  access: EffectiveAccessDto(
    gates: const [
      GateAccessDto(
        restrictedAt: null,
        gateId: 'g1',
        type: GateAccessDtoType.vehicle,
        name: 'Main gate',
        allowed: true,
      ),
      GateAccessDto(
        restrictedAt: GateAccessDtoRestrictedAt.unit,
        gateId: 'g2',
        type: GateAccessDtoType.pedestrian,
        name: 'Garage',
        allowed: false,
      ),
    ],
    services: services,
  ),
);

SyncControllerDto _controller(String id, String secret) => SyncControllerDto(
  id: id,
  contractId: 'c1',
  name: 'Lobby $id',
  bleName: 'BLUTY-$id',
  secret: secret,
  gateIds: const ['g1', 'g2'],
);

final _syncedAt = DateTime.utc(2026, 10, 18, 12);

final _response = SyncResponseDto(
  memberships: [
    _membership(
      'm1',
      schedule: const [
        ScheduleWindowDto(
          dayOfWeek: ScheduleWindowDtoDayOfWeek.monday,
          start: '08:00',
          end: '24:00',
        ),
      ],
      services: const [
        ServiceAccessDto(
          service: ServiceAccessDtoService.bleOpen,
          restrictedAt: null,
          allowed: true,
        ),
        ServiceAccessDto(
          service: ServiceAccessDtoService.remoteOpen,
          restrictedAt: ServiceAccessDtoRestrictedAt.contract,
          allowed: false,
        ),
      ],
    ),
    _membership('m2'),
  ],
  controllers: [_controller('ctl1', 'secret-1')],
  syncedAt: _syncedAt,
  validityDays: 7,
);

DioException _status(int code, {Object? body}) => DioException.badResponse(
  statusCode: code,
  requestOptions: RequestOptions(),
  response: Response(
    requestOptions: RequestOptions(),
    statusCode: code,
    data: body,
  ),
);

void main() {
  late _MockSyncClient client;
  late _MockAuthClient authClient;
  late AppDatabase db;
  late ControllerSecretStore secrets;
  late Talker talker;
  late ApiSyncRepository repository;

  setUp(() {
    client = _MockSyncClient();
    final api = _MockApi();
    when(() => api.appSync).thenReturn(client);
    authClient = _MockAuthClient();
    when(() => api.appAuth).thenReturn(authClient);
    when(authClient.appAuthMe).thenAnswer((_) async => profileDto);
    final device = _MockDevice();
    when(() => device.identifier).thenAnswer((_) async => 'device-1');
    db = AppDatabase(NativeDatabase.memory());
    FlutterSecureStorage.setMockInitialValues({});
    secrets = ControllerSecretStore(const FlutterSecureStorage());
    talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    repository = ApiSyncRepository(api, device, db, secrets, talker);
  });
  tearDown(() => db.close());

  void respond(SyncResponseDto response) => when(
    () =>
        client.appSyncSync(xDeviceIdentifier: any(named: 'xDeviceIdentifier')),
  ).thenAnswer((_) async => response);

  void fail(Object error) => when(
    () =>
        client.appSyncSync(xDeviceIdentifier: any(named: 'xDeviceIdentifier')),
  ).thenThrow(error);

  group('sync', () {
    test("asks for this phone's data", () async {
      respond(_response);

      await repository.sync();

      verify(() => client.appSyncSync(xDeviceIdentifier: 'device-1')).called(1);
    });

    test('stores what the API returns, in its order', () async {
      respond(_response);

      expect(await repository.sync(), const Result<void, SyncFailure>.ok(null));

      final memberships = await (db.select(
        db.memberships,
      )..orderBy([(m) => OrderingTerm(expression: m.position)])).get();
      expect(
        [
          for (final m in memberships)
            (m.id, m.role, m.scheduleMode, m.unitLabel, m.position),
        ],
        [
          ('m1', 'primary', 'scheduled', 'Apto m1', 0),
          ('m2', 'primary', 'always', 'Apto m2', 1),
        ],
      );
      final first = memberships.first;
      expect(
        (first.contractId, first.contractName, first.contractTimezone),
        ('c1', 'Torres del Parque', 'America/Caracas'),
      );
      expect(
        (
          first.maxPrimaryPerUnit,
          first.maxSecondaryPerUnit,
          first.maxEmployeePerUnit,
        ),
        (2, 4, 3),
      );

      final window = await db.select(db.scheduleWindows).getSingle();
      expect(
        (
          window.membershipId,
          window.dayOfWeek,
          window.startTime,
          window.endTime,
        ),
        ('m1', 'monday', '08:00', '24:00'),
      );

      final gates = await (db.select(
        db.gateAccesses,
      )..where((g) => g.membershipId.equals('m1'))).get();
      expect(
        {
          for (final g in gates)
            (g.gateId, g.name, g.type, g.allowed, g.restrictedAt),
        },
        {
          ('g1', 'Main gate', 'vehicle', true, null),
          ('g2', 'Garage', 'pedestrian', false, 'unit'),
        },
      );

      final services = await db.select(db.serviceAccesses).get();
      expect(
        {
          for (final s in services)
            (s.membershipId, s.service, s.allowed, s.restrictedAt),
        },
        {
          ('m1', 'ble_open', true, null),
          ('m1', 'remote_open', false, 'contract'),
        },
      );

      final controller = await db.select(db.controllers).getSingle();
      expect(
        (
          controller.id,
          controller.contractId,
          controller.name,
          controller.bleName,
        ),
        ('ctl1', 'c1', 'Lobby ctl1', 'BLUTY-ctl1'),
      );
      expect(
        {for (final g in await db.select(db.controllerGates).get()) g.gateId},
        {'g1', 'g2'},
      );

      final state = await db.syncState();
      expect((state?.syncedAt.toUtc(), state?.validityDays), (_syncedAt, 7));
    });

    test('stores who is logged in, for Inicio without internet', () async {
      respond(_response);

      await repository.sync();

      final user = await db.select(db.users).getSingle();
      expect(
        (user.id, user.fullName, user.phone),
        ('u1', 'María Pérez', '+584121234567'),
      );
      expect(
        (user.deviceName, user.deviceBoundAt?.toUtc()),
        ('Pixel 8', DateTime.utc(2026, 10)),
      );
    });

    test('keeps the contract chosen on this phone', () async {
      respond(_response);
      await repository.sync();
      await db.setPreference('active_membership_id', 'm2');

      await repository.sync();

      expect(await db.preference('active_membership_id'), 'm2');
    });

    test('stores the new sync even if who is logged in cannot be read, '
        'keeping the person from before', () async {
      respond(_response);
      await repository.sync();
      respond(
        SyncResponseDto(
          memberships: [_membership('m3')],
          controllers: [_controller('ctl2', 'secret-2')],
          syncedAt: _syncedAt.add(const Duration(days: 1)),
          validityDays: 5,
        ),
      );
      when(authClient.appAuthMe).thenThrow(
        DioException.connectionError(
          requestOptions: RequestOptions(),
          reason: 'offline',
        ),
      );

      expect(await repository.sync(), const Result<void, SyncFailure>.ok(null));

      expect((await db.select(db.users).getSingle()).fullName, 'María Pérez');
      expect(
        [for (final m in await db.select(db.memberships).get()) m.id],
        ['m3'],
      );
      expect((await db.syncState())?.validityDays, 5);
      expect(await secrets.read('ctl2'), 'secret-2');
    });

    test(
      'a first sync without who is logged in still stores the rest',
      () async {
        respond(_response);
        when(authClient.appAuthMe).thenThrow(_status(500));

        expect(
          await repository.sync(),
          const Result<void, SyncFailure>.ok(null),
        );

        expect(await db.select(db.users).get(), isEmpty);
        expect(await db.select(db.memberships).get(), hasLength(2));
      },
    );

    test('keeps the secrets in secure storage only', () async {
      respond(_response);

      await repository.sync();

      expect(await secrets.read('ctl1'), 'secret-1');
      final everything = await db
          .customSelect('SELECT * FROM controllers')
          .get();
      expect(everything.single.data.values, isNot(contains('secret-1')));
    });

    test('replaces the previous sync', () async {
      respond(_response);
      await repository.sync();

      respond(
        SyncResponseDto(
          memberships: [_membership('m3')],
          controllers: [_controller('ctl2', 'secret-2')],
          syncedAt: _syncedAt.add(const Duration(days: 1)),
          validityDays: 5,
        ),
      );
      await repository.sync();

      expect(
        [for (final m in await db.select(db.memberships).get()) m.id],
        ['m3'],
      );
      expect(await db.select(db.scheduleWindows).get(), isEmpty);
      expect(
        [for (final c in await db.select(db.controllers).get()) c.id],
        ['ctl2'],
      );
      expect(await secrets.read('ctl1'), isNull);
      expect(await secrets.read('ctl2'), 'secret-2');
      expect((await db.syncState())?.validityDays, 5);
    });

    test('keeps the previous sync when the new one cannot be stored', () async {
      respond(_response);
      await repository.sync();

      // Two memberships with the same id break the primary key midway.
      respond(
        SyncResponseDto(
          memberships: [_membership('m3'), _membership('m3')],
          controllers: [_controller('ctl2', 'secret-2')],
          syncedAt: _syncedAt.add(const Duration(days: 1)),
          validityDays: 5,
        ),
      );

      expect(
        await repository.sync(),
        const Result<void, SyncFailure>.failure(SyncFailure.unknown),
      );
      expect(
        {for (final m in await db.select(db.memberships).get()) m.id},
        {'m1', 'm2'},
      );
      expect(
        [for (final c in await db.select(db.controllers).get()) c.id],
        ['ctl1'],
      );
      expect((await db.syncState())?.validityDays, 7);
    });

    test('keeps the previous sync when the secrets cannot be saved', () async {
      respond(_response);
      await repository.sync();
      respond(
        SyncResponseDto(
          memberships: [_membership('m3')],
          controllers: [_controller('ctl2', 'secret-2')],
          syncedAt: _syncedAt.add(const Duration(days: 1)),
          validityDays: 5,
        ),
      );
      final failing = _FailingSecrets();
      final api = _MockApi();
      when(() => api.appSync).thenReturn(client);
      when(() => api.appAuth).thenReturn(authClient);
      final device = _MockDevice();
      when(() => device.identifier).thenAnswer((_) async => 'device-1');

      expect(
        await ApiSyncRepository(api, device, db, failing, talker).sync(),
        const Result<void, SyncFailure>.failure(SyncFailure.unknown),
      );
      expect(
        {for (final m in await db.select(db.memberships).get()) m.id},
        {'m1', 'm2'},
      );
      expect((await db.syncState())?.validityDays, 7);
      expect(await secrets.read('ctl1'), 'secret-1');
    });

    test('an answer it cannot read is unknown', () async {
      fail(TypeError());

      expect(
        await repository.sync(),
        const Result<void, SyncFailure>.failure(SyncFailure.unknown),
      );
    });

    test('says when there is no network, keeping what it had', () async {
      respond(_response);
      await repository.sync();
      fail(
        DioException.connectionError(
          requestOptions: RequestOptions(),
          reason: 'offline',
        ),
      );

      expect(
        await repository.sync(),
        const Result<void, SyncFailure>.failure(SyncFailure.offline),
      );
      expect(await db.select(db.memberships).get(), hasLength(2));
      expect(await secrets.read('ctl1'), 'secret-1');
    });

    test('says when the number is bound to another phone', () async {
      fail(_status(409, body: {'code': 'DEVICE_MISMATCH'}));

      expect(
        await repository.sync(),
        const Result<void, SyncFailure>.failure(SyncFailure.deviceMismatch),
      );
    });

    test('a conflict that is not JSON is unknown', () async {
      fail(_status(409, body: '<html>Conflict</html>'));

      expect(
        await repository.sync(),
        const Result<void, SyncFailure>.failure(SyncFailure.unknown),
      );
    });

    test('another conflict is not taken for a device mismatch', () async {
      fail(_status(409, body: {'code': 'SOMETHING_ELSE'}));

      expect(
        await repository.sync(),
        const Result<void, SyncFailure>.failure(SyncFailure.unknown),
      );
    });

    test('logs why it failed, never what the API sent', () async {
      // An error whose text carries a secret from the answer.
      fail(StateError('bad controller {"secret": "secret-1"}'));

      await repository.sync();

      final logs = talker.history.map((log) => log.generateTextMessage());
      expect(logs, isNotEmpty);
      expect(logs.join('\n'), isNot(contains('secret-1')));
    });

    test('one sync at a time: a second call joins the running one', () async {
      final answer = Completer<SyncResponseDto>();
      when(
        () => client.appSyncSync(
          xDeviceIdentifier: any(named: 'xDeviceIdentifier'),
        ),
      ).thenAnswer((_) => answer.future);

      final first = repository.sync();
      final second = repository.sync();
      answer.complete(_response);

      expect(await first, const Result<void, SyncFailure>.ok(null));
      expect(await second, const Result<void, SyncFailure>.ok(null));
      verify(
        () => client.appSyncSync(
          xDeviceIdentifier: any(named: 'xDeviceIdentifier'),
        ),
      ).called(1);
    });

    test('any other error is unknown', () async {
      fail(_status(500));

      expect(
        await repository.sync(),
        const Result<void, SyncFailure>.failure(SyncFailure.unknown),
      );
    });

    test('keeps values this version of the app does not know as unknown, '
        'and drops services and days it cannot use', () async {
      respond(
        SyncResponseDto(
          memberships: [
            _membership(
              'm1',
              role: SyncMembershipDtoRole.$unknown,
              schedule: const [
                ScheduleWindowDto(
                  dayOfWeek: ScheduleWindowDtoDayOfWeek.$unknown,
                  start: '08:00',
                  end: '18:00',
                ),
                ScheduleWindowDto(
                  dayOfWeek: ScheduleWindowDtoDayOfWeek.friday,
                  start: '08:00',
                  end: '18:00',
                ),
              ],
              services: const [
                ServiceAccessDto(
                  service: ServiceAccessDtoService.$unknown,
                  restrictedAt: null,
                  allowed: true,
                ),
                ServiceAccessDto(
                  service: ServiceAccessDtoService.bleOpen,
                  restrictedAt: ServiceAccessDtoRestrictedAt.$unknown,
                  allowed: false,
                ),
              ],
            ),
          ],
          controllers: const [],
          syncedAt: _syncedAt,
          validityDays: 7,
        ),
      );

      expect(await repository.sync(), const Result<void, SyncFailure>.ok(null));

      expect((await db.select(db.memberships).getSingle()).role, 'unknown');
      expect(
        [
          for (final w in await db.select(db.scheduleWindows).get())
            w.dayOfWeek,
        ],
        ['friday'],
      );
      final service = await db.select(db.serviceAccesses).getSingle();
      expect(
        (service.service, service.allowed, service.restrictedAt),
        ('ble_open', false, 'unknown'),
      );
    });
  });

  group('clear', () {
    test('forgets the stored data and the secrets', () async {
      respond(_response);
      await repository.sync();

      await repository.clear();

      for (final table in db.allTables) {
        expect(
          await db.select(table).get(),
          isEmpty,
          reason: table.actualTableName,
        );
      }
      expect(await secrets.read('ctl1'), isNull);
      expect(await repository.validity(), isNull);
    });

    test('a sync still running cannot write after it', () async {
      final answer = Completer<SyncResponseDto>();
      when(
        () => client.appSyncSync(
          xDeviceIdentifier: any(named: 'xDeviceIdentifier'),
        ),
      ).thenAnswer((_) => answer.future);

      final sync = repository.sync();
      final clear = repository.clear();
      answer.complete(_response);
      await Future.wait<void>([sync, clear]);

      expect(await db.select(db.memberships).get(), isEmpty);
      expect(await secrets.read('ctl1'), isNull);
      expect(await repository.validity(), isNull);
    });

    test('a sync asked after it starts anew instead of joining the old one '
        '(logging out and in again)', () async {
      final oldAnswer = Completer<SyncResponseDto>();
      when(
        () => client.appSyncSync(
          xDeviceIdentifier: any(named: 'xDeviceIdentifier'),
        ),
      ).thenAnswer((_) => oldAnswer.future);
      final old = repository.sync();
      final clear = repository.clear();

      respond(_response);
      final fresh = repository.sync();
      oldAnswer.complete(_response);
      await Future.wait<void>([old, clear, fresh]);

      expect(await db.select(db.memberships).get(), hasLength(2));
      expect(await secrets.read('ctl1'), 'secret-1');
    });
  });

  group('validity', () {
    test('there is none before the first sync', () async {
      expect(await repository.validity(), isNull);
    });

    test('lasts validityDays from the sync', () async {
      respond(_response);
      await repository.sync();

      final validity = await repository.validity();

      expect(validity?.syncedAt.toUtc(), _syncedAt);
      expect(validity?.validUntil.toUtc(), DateTime.utc(2026, 10, 25, 12));
    });
  });

  group('SyncValidity', () {
    final validity = SyncValidity(syncedAt: _syncedAt, validityDays: 7);

    test('is valid until validityDays have passed', () {
      expect(validity.isValidAt(_syncedAt), isTrue);
      expect(validity.isValidAt(DateTime.utc(2026, 10, 25, 11, 59)), isTrue);
    });

    test('expires once they have', () {
      expect(validity.isValidAt(DateTime.utc(2026, 10, 25, 12)), isFalse);
      expect(validity.isValidAt(DateTime.utc(2026, 11, 2)), isFalse);
    });
  });
}
