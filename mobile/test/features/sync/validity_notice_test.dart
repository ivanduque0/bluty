import 'dart:async';

import 'package:bluty/features/sync/domain/sync_validity.dart';
import 'package:bluty/features/sync/presentation/validity_notice.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Synced [ago], valid 7 days.
SyncValidity _syncedAgo(Duration ago) =>
    SyncValidity(syncedAt: DateTime.now().subtract(ago), validityDays: 7);

void main() {
  late int updates;
  late Future<bool> Function() update;

  setUp(() {
    updates = 0;
    update = () async {
      updates++;
      return true;
    };
  });

  Future<AppLocalizations> pumpNotice(
    WidgetTester tester,
    SyncValidity validity,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Column(
            children: [
              ValidityNotice.warning(
                validity: validity,
                onUpdate: () => update(),
              ),
              ValidityNotice.line(validity: validity),
            ],
          ),
        ),
      ),
    );
    return await AppLocalizations.delegate.load(const Locale('es'));
  }

  testWidgets('more than 3 days left: just the quiet line', (tester) async {
    final l10n = await pumpNotice(tester, _syncedAgo(const Duration(hours: 1)));

    expect(
      find.text('Datos al día · válidos 6 días más sin internet'),
      findsOneWidget,
    );
    expect(find.text(l10n.updateNow), findsNothing);
  });

  testWidgets('3 days or less: a warning to update, with "Actualizar ahora"', (
    tester,
  ) async {
    final l10n = await pumpNotice(
      tester,
      _syncedAgo(const Duration(days: 3, hours: 12)),
    );

    expect(find.text('Tus datos vencen en 3 días'), findsOneWidget);
    expect(
      find.text(
        'Actualízalos con internet para seguir abriendo por Bluetooth.',
      ),
      findsOneWidget,
    );
    expect(find.text(l10n.updateNow), findsOneWidget);
  });

  testWidgets('the last day says so', (tester) async {
    await pumpNotice(tester, _syncedAgo(const Duration(days: 6, hours: 20)));

    expect(find.text('Tus datos vencen en menos de un día'), findsOneWidget);
  });

  testWidgets('expired: says since when, with "Actualizar ahora"', (
    tester,
  ) async {
    final l10n = await pumpNotice(
      tester,
      _syncedAgo(const Duration(days: 8, hours: 2)),
    );

    expect(find.text('Tus datos vencieron'), findsOneWidget);
    expect(
      find.text(
        'Hace 8 días que no te conectas. Conéctate a internet para volver '
        'a abrir por Bluetooth.',
      ),
      findsOneWidget,
    );
    expect(find.text(l10n.updateNow), findsOneWidget);
  });

  testWidgets('"Actualizar ahora" syncs, once, showing it is at it', (
    tester,
  ) async {
    final done = Completer<bool>();
    update = () {
      updates++;
      return done.future;
    };
    final l10n = await pumpNotice(tester, _syncedAgo(const Duration(days: 8)));

    await tester.tap(find.text(l10n.updateNow));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    done.complete(true);
    await tester.pump();

    expect(updates, 1);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets("says when it couldn't update, and lets the person retry", (
    tester,
  ) async {
    update = () async {
      updates++;
      return false;
    };
    final l10n = await pumpNotice(tester, _syncedAgo(const Duration(days: 5)));

    await tester.tap(find.text(l10n.updateNow));
    await tester.pump();

    expect(find.text(l10n.updateFailed), findsOneWidget);
    await tester.tap(find.text(l10n.updateNow));
    await tester.pump();
    expect(updates, 2);
  });

  testWidgets('each part shows only in its own case', (tester) async {
    Future<void> pumpPart(Widget part) => tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: part),
      ),
    );
    final l10n = await AppLocalizations.delegate.load(const Locale('es'));
    final fresh = _syncedAgo(const Duration(hours: 1));
    final expiring = _syncedAgo(const Duration(days: 5));

    await pumpPart(ValidityNotice.warning(validity: fresh, onUpdate: update));
    expect(find.byType(Text), findsNothing);

    await pumpPart(ValidityNotice.line(validity: expiring));
    expect(find.byType(Text), findsNothing);

    await pumpPart(ValidityNotice.line(validity: fresh));
    expect(find.text(l10n.dataValid(6)), findsOneWidget);
  });
}
