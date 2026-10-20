import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/app/app.dart';
import 'package:bluty/features/settings/domain/app_appearance.dart';
import 'package:bluty/features/settings/domain/settings_repository.dart';
import 'package:bluty/features/settings/presentation/appearance_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSettings extends Mock implements SettingsRepository;

void main() {
  late _MockSettings settings;
  late StreamController<AppAppearance> stored;

  setUpAll(() => registerFallbackValue(AppAppearance.system));

  setUp(() {
    settings = _MockSettings();
    stored = StreamController<AppAppearance>();
    when(settings.watchAppearance).thenAnswer((_) => stored.stream);
    when(() => settings.setAppearance(any())).thenAnswer((_) async {});
  });

  blocTest<AppearanceCubit, AppAppearance>(
    'follows the appearance kept on the phone',
    build: () => AppearanceCubit(settings),
    act: (cubit) async {
      unawaited(cubit.watch());
      stored.add(AppAppearance.dark);
      await Future<void>.delayed(Duration.zero);
      stored.add(AppAppearance.light);
    },
    expect: () => const [AppAppearance.dark, AppAppearance.light],
  );

  test("starts following the phone's", () {
    expect(AppearanceCubit(settings).state, AppAppearance.system);
  });

  test('watching completes once the stored choice is known', () async {
    final cubit = AppearanceCubit(settings);
    var known = false;
    unawaited(cubit.watch().then((_) => known = true));
    await Future<void>.delayed(Duration.zero);
    expect(known, isFalse);

    stored.add(AppAppearance.dark);
    await Future<void>.delayed(Duration.zero);

    expect(known, isTrue);
    await cubit.close();
  });

  test('choosing one keeps it on the phone', () async {
    final cubit = AppearanceCubit(settings);

    await cubit.choose(AppAppearance.dark);

    verify(() => settings.setAppearance(AppAppearance.dark)).called(1);
    await cubit.close();
  });

  test('the app follows it: system, light or dark', () {
    expect(
      [for (final appearance in AppAppearance.values) themeModeOf(appearance)],
      [ThemeMode.system, ThemeMode.light, ThemeMode.dark],
    );
  });
}
