import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:bluty/features/opening/presentation/open_page.dart';
import 'package:bluty/features/sync/domain/sync_validity.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class _MockProfileCubit extends MockCubit<ProfileState> implements ProfileCubit;

void main() {
  late _MockProfileCubit cubit;

  /// Synced [ago], valid 7 days.
  ProfileState syncedAgo(Duration ago) => ProfileState.loaded(
    profile.copyWith(
      validity: SyncValidity(
        syncedAt: DateTime.now().subtract(ago),
        validityDays: 7,
      ),
    ),
  );

  setUp(() {
    cubit = _MockProfileCubit();
    when(() => cubit.watch()).thenReturn(null);
    when(cubit.refresh).thenAnswer((_) async => true);
    when(() => cubit.state).thenReturn(syncedAgo(const Duration(hours: 1)));
    getIt.registerFactory<ProfileCubit>(() => cubit);
  });

  tearDown(getIt.reset);

  Future<AppLocalizations> pumpOpen(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: OpenPage(),
      ),
    );
    await tester.pump();
    return await AppLocalizations.delegate.load(const Locale('es'));
  }

  testWidgets('says where: the active contract and unit', (tester) async {
    await pumpOpen(tester);

    expect(find.text('Abrir'), findsOneWidget);
    expect(find.text('Torres del Parque · Apto 301'), findsOneWidget);
  });

  testWidgets('Bluetooth chosen; internet not yet available', (tester) async {
    await pumpOpen(tester);

    final channels = tester.widget<SegmentedButton<Object>>(
      find.byWidgetPredicate((w) => w is SegmentedButton),
    );
    expect(channels.selected.single.toString(), contains('bluetooth'));
    expect(
      channels.segments
          .firstWhere((s) => s.value.toString().contains('internet'))
          .enabled,
      isFalse,
    );
  });

  testWidgets('"Entrar" and "Salir", to find the accesses nearby', (
    tester,
  ) async {
    final l10n = await pumpOpen(tester);

    expect(find.text('Entrar'), findsOneWidget);
    expect(find.text('Salir'), findsOneWidget);
    expect(find.text('Busca los accesos cercanos'), findsNWidgets(2));
    expect(find.text(l10n.openUnavailable), findsNothing);
  });

  testWidgets('3 days or less: the warning first of all, cards still usable', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(syncedAgo(const Duration(days: 5)));
    final l10n = await pumpOpen(tester);

    expect(find.text(l10n.updateNow), findsOneWidget);
    expect(
      tester.getTopLeft(find.text(l10n.dataExpiring(1))).dy,
      lessThan(tester.getTopLeft(find.text('Entrar')).dy),
    );
    expect(find.text(l10n.openUnavailable), findsNothing);
  });

  testWidgets('expired: the warning, and nothing to open until it updates', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(syncedAgo(const Duration(days: 8)));
    final l10n = await pumpOpen(tester);

    expect(find.text(l10n.dataExpiredTitle), findsOneWidget);
    expect(find.text('No disponible sin actualizar'), findsNWidgets(2));
    expect(find.text('Busca los accesos cercanos'), findsNothing);
  });

  testWidgets('"Actualizar ahora" syncs', (tester) async {
    when(() => cubit.state).thenReturn(syncedAgo(const Duration(days: 8)));
    final l10n = await pumpOpen(tester);

    await tester.tap(find.text(l10n.updateNow));
    await tester.pump();

    verify(cubit.refresh).called(1);
  });
}
