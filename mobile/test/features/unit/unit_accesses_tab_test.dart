import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/app/router.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:bluty/features/unit/domain/unit_access.dart';
import 'package:bluty/features/unit/domain/unit_failure.dart';
import 'package:bluty/features/unit/presentation/unit_accesses_cubit.dart';
import 'package:bluty/features/unit/presentation/unit_members_cubit.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class _MockProfileCubit extends MockCubit<ProfileState> implements ProfileCubit;

class _MockMembersCubit extends MockCubit<UnitMembersState>
    implements UnitMembersCubit;

class _MockAccessesCubit extends MockCubit<UnitAccessesState>
    implements UnitAccessesCubit;

final _now = DateTime.now();
final _today = DateTime(_now.year, _now.month, _now.day);

UnitAccess _access(
  String id, {
  required DateTime at,
  String name = 'José Pérez',
  AccessResult result = AccessResult.granted,
  AccessDirection? direction = AccessDirection.entry,
  AccessChannel channel = AccessChannel.bluetooth,
  AccessReason? reason,
}) => UnitAccess(
  id: id,
  personName: name,
  phone: '+584243001122',
  gateName: 'Portón vehicular',
  direction: direction,
  channel: channel,
  result: result,
  reason: reason,
  occurredAt: at,
);

final List<UnitAccess> _log = [
  _access('e1', at: _today.add(const Duration(hours: 18, minutes: 42))),
  _access(
    'e2',
    at: _today.add(const Duration(hours: 15, minutes: 20)),
    name: 'Luisa Rojas',
    result: AccessResult.denied,
    channel: AccessChannel.internet,
    reason: AccessReason.outsideSchedule,
  ),
  _access(
    'e3',
    at: _today.subtract(const Duration(hours: 2, minutes: 50)),
    direction: AccessDirection.exit,
  ),
  _access('e4', at: _today.subtract(const Duration(days: 4))),
];

void main() {
  late _MockProfileCubit profileCubit;
  late _MockMembersCubit members;
  late _MockAccessesCubit accesses;

  setUpAll(() => registerFallbackValue(const AccessFilters()));

  setUp(() {
    profileCubit = _MockProfileCubit();
    members = _MockMembersCubit();
    accesses = _MockAccessesCubit();
    when(() => profileCubit.watch()).thenReturn(null);
    when(() => profileCubit.state).thenReturn(
      ProfileState.loaded(
        profile.copyWith(
          memberships: [
            profile.memberships.single.copyWith(
              gates: const [
                ContractGate(id: 'g1', name: 'Garaje'),
                ContractGate(id: 'g2', name: 'Portón vehicular'),
              ],
            ),
          ],
        ),
      ),
    );
    when(
      () => members.load(
        contractId: any(named: 'contractId'),
        unitId: any(named: 'unitId'),
      ),
    ).thenAnswer((_) async {});
    when(() => members.state).thenReturn(const UnitMembersState.loaded([]));
    when(
      () => accesses.start(
        contractId: any(named: 'contractId'),
        unitId: any(named: 'unitId'),
      ),
    ).thenAnswer((_) async {});
    when(accesses.retry).thenAnswer((_) async {});
    when(accesses.loadMore).thenAnswer((_) async {});
    when(accesses.refresh).thenAnswer((_) async {});
    when(() => accesses.applyFilters(any())).thenAnswer((_) async {});
    when(() => accesses.searchChanged(any())).thenAnswer((_) async {});
    when(
      () => accesses.state,
    ).thenReturn(UnitAccessesState(status: AccessesStatus.loaded, items: _log));
    getIt
      ..registerFactory<ProfileCubit>(() => profileCubit)
      ..registerFactory<UnitMembersCubit>(() => members)
      ..registerFactory<UnitAccessesCubit>(() => accesses);
  });

  tearDown(getIt.reset);

  /// "Mi unidad" from Inicio, on its "Accesos" tab.
  Future<AppLocalizations> pumpAccesses(WidgetTester tester) async {
    final router = GoRouter(routes: $appRoutes);
    await tester.pumpWidget(
      MaterialApp.router(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    unawaited(
      router.push(const MyUnitRoute(contractId: 'c1', unitId: 'un1').location),
    );
    await tester.pumpAndSettle();
    final l10n = await AppLocalizations.delegate.load(const Locale('es'));
    await tester.tap(find.text(l10n.unitAccesses));
    await tester.pumpAndSettle();
    return l10n;
  }

  testWidgets('opening "Accesos" loads the unit\'s log', (tester) async {
    await pumpAccesses(tester);

    verify(() => accesses.start(contractId: 'c1', unitId: 'un1')).called(1);
  });

  testWidgets('groups the log by day, newest first: who, where, which way, '
      'when and how; denied ones say why', (tester) async {
    await pumpAccesses(tester);

    expect(find.text('HOY'), findsOneWidget);
    expect(find.text('AYER'), findsOneWidget);
    expect(find.text('José Pérez'), findsNWidgets(3));
    expect(find.text('Entrada · Portón vehicular'), findsNWidgets(2));
    expect(find.text('Salida · Portón vehicular'), findsOneWidget);
    expect(find.text('18:42'), findsOneWidget);
    expect(find.text('Bluetooth'), findsNWidgets(3));
    expect(find.text('Internet'), findsOneWidget);
    expect(find.text('Denegado · fuera de su horario'), findsOneWidget);
  });

  testWidgets('an access opens its detail, and closes', (tester) async {
    final l10n = await pumpAccesses(tester);

    await tester.tap(find.text('Luisa Rojas'));
    await tester.pumpAndSettle();

    for (final text in [
      'Denegado',
      'Fuera de su horario',
      l10n.detailPerson,
      '+58 424 300 1122',
      l10n.gateLabel,
      'Portón vehicular',
      l10n.directionLabel,
      'Entrada',
      l10n.detailChannel,
      'Hoy, 15:20',
    ]) {
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text(text),
        ),
        findsOneWidget,
        reason: text,
      );
    }

    await tester.tap(find.text(l10n.close));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('searches by name or phone after a pause in typing', (
    tester,
  ) async {
    final l10n = await pumpAccesses(tester);

    await tester.enterText(
      find.widgetWithText(TextField, l10n.searchNameOrPhone),
      'Lu',
    );
    await tester.pump(const Duration(milliseconds: 100));
    verifyNever(() => accesses.searchChanged(any()));
    await tester.pump(const Duration(milliseconds: 500));

    verify(() => accesses.searchChanged('Lu')).called(1);
  });

  testWidgets('"Filtrar accesos" applies which way, the result and the gate; '
      '"Limpiar" clears them', (tester) async {
    final l10n = await pumpAccesses(tester);

    await tester.tap(find.byTooltip(l10n.filterAccesses));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.directionExits));
    await tester.tap(find.text(l10n.resultDenied));
    await tester.tap(find.text(l10n.allGates));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Garaje').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.applyFilters));
    await tester.pumpAndSettle();

    verify(
      () => accesses.applyFilters(
        const AccessFilters(
          direction: AccessDirection.exit,
          result: AccessResult.denied,
          gateId: 'g1',
        ),
      ),
    ).called(1);

    await tester.tap(find.byTooltip(l10n.filterAccesses));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.directionExits));
    await tester.tap(find.text(l10n.clearFilters));
    await tester.tap(find.text(l10n.applyFilters));
    await tester.pumpAndSettle();

    verify(() => accesses.applyFilters(const AccessFilters())).called(1);
  });

  testWidgets('picks the dates', (tester) async {
    final l10n = await pumpAccesses(tester);
    await tester.tap(find.byTooltip(l10n.filterAccesses));
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.scheduleFrom));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1').last);
    final ok = MaterialLocalizations.of(
      tester.element(find.byType(DatePickerDialog)),
    ).okButtonLabel;
    await tester.tap(find.text(ok));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.applyFilters));
    await tester.pumpAndSettle();

    verify(
      () => accesses.applyFilters(
        AccessFilters(fromDay: DateTime(_now.year, _now.month)),
      ),
    ).called(1);
  });

  testWidgets(
    'the sheet opens with the filters applied, marked on the button',
    (tester) async {
      when(() => accesses.state).thenReturn(
        UnitAccessesState(
          status: AccessesStatus.loaded,
          items: _log,
          filters: AccessFilters(
            fromDay: DateTime(2026, 10),
            result: AccessResult.failed,
          ),
        ),
      );
      final l10n = await pumpAccesses(tester);

      expect(find.byType(Badge), findsOneWidget);
      await tester.tap(find.byTooltip(l10n.filterAccesses));
      await tester.pumpAndSettle();

      expect(find.text(l10n.accessDate(DateTime(2026, 10))), findsOneWidget);
      final failed = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, l10n.resultFailed),
      );
      expect(failed.selected, isTrue);
    },
  );

  testWidgets('asks for more when it reaches the end', (tester) async {
    when(() => accesses.state).thenReturn(
      UnitAccessesState(
        status: AccessesStatus.loaded,
        items: _log,
        nextCursor: 'c2',
      ),
    );
    await pumpAccesses(tester);

    await tester.fling(find.text('18:42'), const Offset(0, -2000), 3000);
    await tester.pumpAndSettle();

    verify(accesses.loadMore).called(greaterThanOrEqualTo(1));
  });

  testWidgets('more that failed can be retried', (tester) async {
    when(() => accesses.state).thenReturn(
      UnitAccessesState(
        status: AccessesStatus.loaded,
        items: [_log.first],
        nextCursor: 'c2',
        moreFailed: true,
      ),
    );
    final l10n = await pumpAccesses(tester);

    expect(find.text(l10n.accessesMoreError), findsOneWidget);
    await tester.tap(find.text(l10n.retry));

    verify(accesses.loadMore).called(1);
  });

  testWidgets('pulling down refreshes the log', (tester) async {
    await pumpAccesses(tester);

    await tester.fling(find.text('HOY'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    verify(accesses.refresh).called(1);
  });

  testWidgets('a refresh that fails says so, keeping the log', (tester) async {
    final loaded = UnitAccessesState(
      status: AccessesStatus.loaded,
      items: _log,
    );
    whenListen(
      accesses,
      Stream.fromFuture(
        Future<void>.delayed(const Duration(milliseconds: 100))
            .then((_) => loaded.copyWith(refreshFailed: true)),
      ),
      initialState: loaded,
    );
    final l10n = await pumpAccesses(tester);
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text(l10n.accessesRefreshError), findsOneWidget);
    expect(find.text('HOY'), findsOneWidget);
  });

  testWidgets('the search takes up to 60 characters, as the backend', (
    tester,
  ) async {
    final l10n = await pumpAccesses(tester);

    await tester.enterText(
      find.widgetWithText(TextField, l10n.searchNameOrPhone),
      'a' * 70,
    );

    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text.length,
      60,
    );
  });

  testWidgets('a gate no longer in the contract is dropped from the filters', (
    tester,
  ) async {
    when(() => accesses.state).thenReturn(
      UnitAccessesState(
        status: AccessesStatus.loaded,
        items: _log,
        filters: const AccessFilters(gateId: 'gone'),
      ),
    );
    final l10n = await pumpAccesses(tester);

    await tester.tap(find.byTooltip(l10n.filterAccesses));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.applyFilters));
    await tester.pumpAndSettle();

    verify(() => accesses.applyFilters(const AccessFilters())).called(1);
  });

  testWidgets('says when there are none, or none with the filters', (
    tester,
  ) async {
    when(() => accesses.state)
        .thenReturn(const UnitAccessesState(status: AccessesStatus.loaded));
    final l10n = await pumpAccesses(tester);
    expect(find.text(l10n.noAccesses), findsOneWidget);
  });

  testWidgets('none with the filters', (tester) async {
    when(() => accesses.state).thenReturn(
      const UnitAccessesState(
        status: AccessesStatus.loaded,
        filters: AccessFilters(search: 'Lu'),
      ),
    );
    final l10n = await pumpAccesses(tester);
    expect(find.text(l10n.noAccessesFiltered), findsOneWidget);
  });

  testWidgets('without network, says so and retries', (tester) async {
    when(() => accesses.state).thenReturn(
      const UnitAccessesState(
        status: AccessesStatus.failed,
        failure: UnitFailure.offline,
      ),
    );
    final l10n = await pumpAccesses(tester);

    expect(find.text(l10n.unitOffline), findsOneWidget);
    await tester.tap(find.text(l10n.retry));

    verify(accesses.retry).called(1);
  });
}
