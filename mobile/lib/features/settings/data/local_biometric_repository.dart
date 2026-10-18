import 'package:bluty/core/database/app_database.dart';
import 'package:bluty/features/settings/domain/biometric_repository.dart';
import 'package:injectable/injectable.dart';
import 'package:local_auth/local_auth.dart';

/// `local_auth` for the prompt; the setting in the local database's
/// `Preferences`, which signing out wipes.
@LazySingleton(as: BiometricRepository)
class LocalBiometricRepository implements BiometricRepository {
  LocalBiometricRepository(this._auth, this._db);

  final LocalAuthentication _auth;
  final AppDatabase _db;

  static const _enabledKey = 'biometrics_enabled';

  @override
  Future<bool> get isAvailable async {
    try {
      return (await _auth.getAvailableBiometrics()).isNotEmpty;
      // Any error (the plugin's, or the channel's) means it can't be used.
      // ignore: avoid_catches_without_on_clauses
    } catch (_) {
      return false;
    }
  }

  @override
  Stream<bool> watchEnabled() =>
      (_db.select(_db.preferences)..where((row) => row.key.equals(_enabledKey)))
          .watchSingleOrNull()
          .map((row) => row?.value == 'true');

  @override
  Future<void> setEnabled({required bool enabled}) =>
      _db.setPreference(_enabledKey, '$enabled');

  @override
  Future<bool> confirm(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        // The fingerprint / face, not the phone's PIN: that's the setting.
        biometricOnly: true,
        // The prompt may briefly background the app on some phones.
        persistAcrossBackgrounding: true,
      );
      // Locked out, not set up, the channel failing: never a confirmation.
      // ignore: avoid_catches_without_on_clauses
    } catch (_) {
      return false;
    }
  }
}
