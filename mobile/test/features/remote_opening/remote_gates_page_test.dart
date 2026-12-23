import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/result.dart';
import 'package:bluty/core/time/time_zones.dart';
import 'package:bluty/features/auth/domain/auth_repository.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/domain/profile_repository.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/opening_membership.dart';
import 'package:bluty/features/opening/domain/opening_repository.dart';
import 'package:bluty/features/remote_opening/domain/remote_opening.dart';
import 'package:bluty/features/remote_opening/domain/remote_opening_repository.dart';
import 'package:bluty/features/remote_opening/presentation/remote_gates_cubit.dart';
import 'package:bluty/features/remote_opening/presentation/remote_gates_page.dart';
import 'package:bluty/features/remote_opening/presentation/remote_opening_cubit.dart';
import 'package:bluty/features/remote_opening/presentation/remote_opening_page.dart';
import 'package:bluty/features/settings/domain/biometric_repository.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class _MockOpening extends Mock implements OpeningRepository;

class _MockProfiles extends Mock implements ProfileRepository;

class _MockRemote extends Mock implements RemoteOpeningRepository;

class _MockBiometrics extends Mock implements BiometricRepository;

class _MockAuth extends Mock implements AuthRepository;

const _anyCommand = RemoteOpeningCommand(
  gateId: 'g',
  membershipId: 'm',
  direction: OpenDirection.entry,
  eventId: 'e',
);

OpeningMembership _membership() => const OpeningMembership(
  id: 'm1',
  contractId: 'torres',
  contractName: 'Torres del Parque',
  unitId: 'un-1',
  unitLabel: 'Apto 301',
  role: MemberRole.primary,
  suspended: false,
  scheduleMode: ScheduleMode.always,
  schedule: [],
  timeZone: 'America/Bogota',
  gates: {
    'g-car': GateAccess(
      name: 'Portón vehicular',
      type: GateType.vehicle,
      allowed: true,
    ),
    'g-gym': GateAccess(
      name: 'Gimnasio',
      type: GateType.pedestrian,
      allowed: false,
      restrictedAt: RestrictionLevel.contract,
    ),
  },
  services: {OpeningService.internet: ServiceAccess(allowed: true)},
);

void main() {
  late _MockOpening opening;
  late _MockRemote remote;

  setUpAll(() {
    loadTimeZones();
    registerFallbackValue(_anyCommand);
  });

  setUp(() {
    opening = _MockOpening();
    when(opening.memberships).thenAnswer((_) async => [_membership()]);
    final profiles = _MockProfiles();
    when(profiles.watchProfile).thenAnswer((_) => Stream.value(profile));
    getIt.registerFactory<RemoteGatesCubit>(
      () => RemoteGatesCubit(opening, profiles),
    );
    remote = _MockRemote();
    when(() => remote.open(any())).thenAnswer(
      (_) async => const Result.ok(
        RemoteOpeningOutcome.denied(RemoteDenialReason.gateRestricted),
      ),
    );
    final biometrics = _MockBiometrics();
    when(biometrics.watchEnabled).thenAnswer((_) => Stream.value(false));
    getIt.registerFactory<RemoteOpeningCubit>(
      () => RemoteOpeningCubit(remote, biometrics, _MockAuth()),
    );
  });

  tearDown(getIt.reset);

  Future<void> pumpPage(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/remote',
      routes: [
        GoRoute(
          path: '/remote',
          builder: (_, _) =>
              const RemoteGatesPage(direction: OpenDirection.exit),
        ),
        GoRoute(
          path: '/remote-opening',
          builder: (_, state) =>
              RemoteOpeningPage(request: state.extra! as RemoteOpeningRequest),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('every gate of the active contract, the blocked one grey with '
      'why', (tester) async {
    await pumpPage(tester);

    expect(find.text('Salir'), findsOneWidget);
    expect(find.text('Por internet'), findsOneWidget);
    expect(find.text('Portón vehicular'), findsOneWidget);
    expect(find.text('Salida'), findsOneWidget);
    expect(find.text('Gimnasio'), findsOneWidget);
    expect(find.text('Restringido por el edificio'), findsOneWidget);
    expect(
      find.text(
        'Las puertas en gris parecen bloqueadas: se confirma al abrir.',
      ),
      findsOneWidget,
    );
    // Both can be opened: the backend decides.
    expect(find.text('Abrir'), findsNWidgets(2));
  });

  testWidgets('each gate shows its type, the blocked one with a lock too', (
    tester,
  ) async {
    await pumpPage(tester);

    expect(find.byIcon(Icons.directions_car_outlined), findsOneWidget);
    expect(find.byIcon(Icons.directions_walk_rounded), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Vehicular')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Peatonal')), findsOneWidget);
  });

  testWidgets('a grey gate can still be tried: the backend says why', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.tap(find.text('Abrir').first);
    await tester.pumpAndSettle();

    final command =
        verify(() => remote.open(captureAny())).captured.single
            as RemoteOpeningCommand;
    expect(command.gateId, 'g-gym');
    expect(command.membershipId, 'm1');
    expect(command.direction, OpenDirection.exit);
    expect(find.byType(RemoteOpeningPage), findsOneWidget);
    expect(find.text('Puerta restringida'), findsOneWidget);
  });

  testWidgets('back from an opening, the gates are read again', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.text('Abrir').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();

    expect(find.byType(RemoteGatesPage), findsOneWidget);
    verify(opening.memberships).called(2);
  });

  testWidgets('nothing synced yet: says so', (tester) async {
    when(opening.memberships).thenAnswer((_) async => []);
    await pumpPage(tester);

    expect(
      find.text(
        'Aún no hay puertas para abrir. Actualiza tus datos con internet.',
      ),
      findsOneWidget,
    );
  });
}
