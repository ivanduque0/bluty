import 'package:bluty/features/settings/domain/app_appearance.dart';
import 'package:bluty/features/settings/domain/app_language.dart';

/// The phone's own settings, kept across sessions.
abstract interface class SettingsRepository {
  /// The language chosen in the app, or null to follow the phone's. Emits
  /// again whenever it changes.
  Stream<AppLanguage?> watchLanguage();

  Future<void> setLanguage(AppLanguage language);

  /// Light, dark, or the phone's ([AppAppearance.system], also without a
  /// choice). Emits again whenever it changes.
  Stream<AppAppearance> watchAppearance();

  Future<void> setAppearance(AppAppearance appearance);
}
