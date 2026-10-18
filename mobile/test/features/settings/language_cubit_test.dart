import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/features/settings/domain/app_language.dart';
import 'package:bluty/features/settings/domain/settings_repository.dart';
import 'package:bluty/features/settings/presentation/language_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSettings extends Mock implements SettingsRepository;

void main() {
  late _MockSettings settings;
  late StreamController<AppLanguage?> stored;

  setUpAll(() => registerFallbackValue(AppLanguage.spanish));

  setUp(() {
    settings = _MockSettings();
    stored = StreamController<AppLanguage?>();
    when(settings.watchLanguage).thenAnswer((_) => stored.stream);
    when(() => settings.setLanguage(any())).thenAnswer((_) async {});
  });

  blocTest<LanguageCubit, AppLanguage?>(
    'follows the language kept on the phone',
    build: () => LanguageCubit(settings),
    act: (cubit) async {
      unawaited(cubit.watch());
      stored.add(AppLanguage.english);
      await Future<void>.delayed(Duration.zero);
      stored.add(null);
    },
    expect: () => const [AppLanguage.english, null],
  );

  test('starts following the phone', () {
    expect(LanguageCubit(settings).state, isNull);
  });

  test('choosing one keeps it on the phone', () async {
    final cubit = LanguageCubit(settings);

    await cubit.choose(AppLanguage.english);

    verify(() => settings.setLanguage(AppLanguage.english)).called(1);
    await cubit.close();
  });
}
