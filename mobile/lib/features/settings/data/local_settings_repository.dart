import 'package:bluty/core/database/app_database.dart';
import 'package:bluty/features/settings/domain/app_appearance.dart';
import 'package:bluty/features/settings/domain/app_language.dart';
import 'package:bluty/features/settings/domain/settings_repository.dart';
import 'package:injectable/injectable.dart';

/// The settings in the local database's `DeviceSettings`, which signing out
/// doesn't wipe.
@LazySingleton(as: SettingsRepository)
class LocalSettingsRepository implements SettingsRepository {
  LocalSettingsRepository(this._db);

  final AppDatabase _db;

  static const _languageKey = 'language';
  static const _appearanceKey = 'appearance';

  @override
  Stream<AppLanguage?> watchLanguage() =>
      (_db.select(_db.deviceSettings)
            ..where((row) => row.key.equals(_languageKey)))
          .watchSingleOrNull()
          .map((row) => AppLanguage.fromCode(row?.value));

  @override
  Future<void> setLanguage(AppLanguage language) =>
      _db.setDeviceSetting(_languageKey, language.code);

  @override
  Stream<AppAppearance> watchAppearance() =>
      (_db.select(_db.deviceSettings)
            ..where((row) => row.key.equals(_appearanceKey)))
          .watchSingleOrNull()
          .map((row) => AppAppearance.fromCode(row?.value));

  @override
  Future<void> setAppearance(AppAppearance appearance) =>
      _db.setDeviceSetting(_appearanceKey, appearance.code);
}
