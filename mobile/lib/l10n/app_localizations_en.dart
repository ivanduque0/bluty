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
  String get loginTagline => 'Your building, one tap away.';

  @override
  String get loginTitle => 'Log in';

  @override
  String get loginSubtitle =>
      'Use the phone your building\'s administration registered.';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get phoneHint => '412 123 4567';

  @override
  String get countryCode => 'Country code';

  @override
  String get countrySearch => 'Search country';

  @override
  String get loginBindingInfo => 'Your account will be bound to this phone.';

  @override
  String get loginButton => 'Continue';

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
  String get greetingMorning => 'Good morning,';

  @override
  String get greetingAfternoon => 'Good afternoon,';

  @override
  String get greetingEvening => 'Good evening,';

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
}
