import 'dart:async';

import 'package:bluty/core/database/app_database.dart';
import 'package:bluty/features/settings/data/local_settings_repository.dart';
import 'package:bluty/features/settings/domain/app_appearance.dart';
import 'package:bluty/features/settings/domain/app_language.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late LocalSettingsRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = LocalSettingsRepository(db);
  });
  tearDown(() => db.close());

  test('without a choice, follows the phone (null)', () async {
    expect(await repository.watchLanguage().first, isNull);
  });

  test('keeps the chosen language and tells when it changes', () async {
    final languages = StreamIterator<AppLanguage?>(repository.watchLanguage());
    await languages.moveNext();
    expect(languages.current, isNull);

    await repository.setLanguage(AppLanguage.english);
    await languages.moveNext();

    expect(languages.current, AppLanguage.english);
    expect(await db.deviceSetting('language'), 'en');
    await languages.cancel();
  });

  test('the choice survives signing out', () async {
    await repository.setLanguage(AppLanguage.spanish);

    await db.clear();

    expect(await repository.watchLanguage().first, AppLanguage.spanish);
  });

  test(
    'a stored language this version does not know follows the phone',
    () async {
      await db.setDeviceSetting('language', 'pt');

      expect(await repository.watchLanguage().first, isNull);
    },
  );

  group('appearance', () {
    test("without a choice, follows the phone's", () async {
      expect(await repository.watchAppearance().first, AppAppearance.system);
    });

    test('keeps the chosen one and tells when it changes', () async {
      final appearances = StreamIterator<AppAppearance>(
        repository.watchAppearance(),
      );
      await appearances.moveNext();

      await repository.setAppearance(AppAppearance.dark);
      await appearances.moveNext();

      expect(appearances.current, AppAppearance.dark);
      expect(await db.deviceSetting('appearance'), 'dark');
      await appearances.cancel();
    });

    test('survives signing out', () async {
      await repository.setAppearance(AppAppearance.light);

      await db.clear();

      expect(await repository.watchAppearance().first, AppAppearance.light);
    });

    test("one this version doesn't know follows the phone's", () async {
      await db.setDeviceSetting('appearance', 'sepia');

      expect(await repository.watchAppearance().first, AppAppearance.system);
    });
  });
}
