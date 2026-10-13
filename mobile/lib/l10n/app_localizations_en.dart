// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Bluty';

  @override
  String get loginTitle => 'Log in with your phone';

  @override
  String get loginSubtitle =>
      'The number your building\'s administration registered you with.';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get phoneHint => '0412-123-4567';

  @override
  String get loginButton => 'Log in';

  @override
  String get loginErrorInvalidPhone => 'That number isn\'t valid.';

  @override
  String get loginErrorNotRegistered =>
      'This number has no access to any building. Ask the administration to add you.';

  @override
  String get loginErrorDeviceMismatch =>
      'Your account is active on another phone. Ask the administration to release it to use this one.';

  @override
  String get loginErrorTooManyAttempts =>
      'Too many attempts. Wait a minute and try again.';

  @override
  String get loginErrorOffline =>
      'Can\'t reach the server. Check your internet connection.';

  @override
  String get loginErrorUnknown => 'Couldn\'t log in. Please try again.';

  @override
  String get signedOutExpired => 'Your session ended. Please log in again.';

  @override
  String get signedOutDeviceReleased =>
      'The administration released this phone. Log in again to bind it.';

  @override
  String get signedOutNotRegistered =>
      'You no longer have access to any building.';

  @override
  String homeGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get myUnits => 'My units';

  @override
  String get noUnits => 'You don\'t belong to any unit.';

  @override
  String get suspended => 'Suspended';

  @override
  String get rolePrimary => 'Primary';

  @override
  String get roleSecondary => 'Secondary';

  @override
  String get roleEmployee => 'Employee';

  @override
  String get logout => 'Log out';

  @override
  String get retry => 'Retry';

  @override
  String get profileError => 'Couldn\'t load your information.';

  @override
  String get logs => 'Logs';
}
