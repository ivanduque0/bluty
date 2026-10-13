import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appName.
  ///
  /// In es, this message translates to:
  /// **'Bluty'**
  String get appName;

  /// No description provided for @loginTitle.
  ///
  /// In es, this message translates to:
  /// **'Entra con tu teléfono'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In es, this message translates to:
  /// **'El número con el que la administración de tu edificio te registró.'**
  String get loginSubtitle;

  /// No description provided for @phoneLabel.
  ///
  /// In es, this message translates to:
  /// **'Teléfono'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In es, this message translates to:
  /// **'0412-123-4567'**
  String get phoneHint;

  /// No description provided for @loginButton.
  ///
  /// In es, this message translates to:
  /// **'Entrar'**
  String get loginButton;

  /// No description provided for @loginErrorInvalidPhone.
  ///
  /// In es, this message translates to:
  /// **'Ese número no es válido.'**
  String get loginErrorInvalidPhone;

  /// No description provided for @loginErrorNotRegistered.
  ///
  /// In es, this message translates to:
  /// **'Este número no tiene acceso a ningún edificio. Pídele a la administración que te agregue.'**
  String get loginErrorNotRegistered;

  /// No description provided for @loginErrorDeviceMismatch.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta está activa en otro teléfono. Pídele a la administración que lo libere para usar este.'**
  String get loginErrorDeviceMismatch;

  /// No description provided for @loginErrorTooManyAttempts.
  ///
  /// In es, this message translates to:
  /// **'Demasiados intentos. Espera un minuto e intenta de nuevo.'**
  String get loginErrorTooManyAttempts;

  /// No description provided for @loginErrorOffline.
  ///
  /// In es, this message translates to:
  /// **'No hay conexión con el servidor. Revisa tu internet.'**
  String get loginErrorOffline;

  /// No description provided for @loginErrorUnknown.
  ///
  /// In es, this message translates to:
  /// **'No se pudo entrar. Intenta de nuevo.'**
  String get loginErrorUnknown;

  /// No description provided for @signedOutExpired.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión terminó. Vuelve a entrar.'**
  String get signedOutExpired;

  /// No description provided for @signedOutDeviceReleased.
  ///
  /// In es, this message translates to:
  /// **'La administración liberó este teléfono. Vuelve a entrar para vincularlo.'**
  String get signedOutDeviceReleased;

  /// No description provided for @signedOutNotRegistered.
  ///
  /// In es, this message translates to:
  /// **'Ya no tienes acceso a ningún edificio.'**
  String get signedOutNotRegistered;

  /// No description provided for @homeGreeting.
  ///
  /// In es, this message translates to:
  /// **'Hola, {name}'**
  String homeGreeting(String name);

  /// No description provided for @myUnits.
  ///
  /// In es, this message translates to:
  /// **'Mis unidades'**
  String get myUnits;

  /// No description provided for @noUnits.
  ///
  /// In es, this message translates to:
  /// **'No perteneces a ninguna unidad.'**
  String get noUnits;

  /// No description provided for @suspended.
  ///
  /// In es, this message translates to:
  /// **'Suspendido'**
  String get suspended;

  /// No description provided for @rolePrimary.
  ///
  /// In es, this message translates to:
  /// **'Principal'**
  String get rolePrimary;

  /// No description provided for @roleSecondary.
  ///
  /// In es, this message translates to:
  /// **'Secundario'**
  String get roleSecondary;

  /// No description provided for @roleEmployee.
  ///
  /// In es, this message translates to:
  /// **'Empleado'**
  String get roleEmployee;

  /// No description provided for @logout.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get logout;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @profileError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar tu información.'**
  String get profileError;

  /// No description provided for @logs.
  ///
  /// In es, this message translates to:
  /// **'Logs'**
  String get logs;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
