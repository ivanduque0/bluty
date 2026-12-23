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
  /// In en, this message translates to:
  /// **'Bluty'**
  String get appName;

  /// No description provided for @loginTagline.
  ///
  /// In en, this message translates to:
  /// **'Your building, one tap away.'**
  String get loginTagline;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use the phone your building\'s administration registered.'**
  String get loginSubtitle;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'412 123 4567'**
  String get phoneHint;

  /// No description provided for @countryCode.
  ///
  /// In en, this message translates to:
  /// **'Country code'**
  String get countryCode;

  /// No description provided for @countrySearch.
  ///
  /// In en, this message translates to:
  /// **'Search country'**
  String get countrySearch;

  /// No description provided for @loginBindingInfo.
  ///
  /// In en, this message translates to:
  /// **'Your account will be bound to this phone.'**
  String get loginBindingInfo;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get loginButton;

  /// No description provided for @loginErrorInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'That number isn\'t valid.'**
  String get loginErrorInvalidPhone;

  /// No description provided for @loginErrorNotRegistered.
  ///
  /// In en, this message translates to:
  /// **'This number has no access to any building. Ask the administration to add you.'**
  String get loginErrorNotRegistered;

  /// No description provided for @loginErrorDeviceMismatch.
  ///
  /// In en, this message translates to:
  /// **'Your account is active on another phone. Ask the administration to release it to use this one.'**
  String get loginErrorDeviceMismatch;

  /// No description provided for @loginErrorTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a minute and try again.'**
  String get loginErrorTooManyAttempts;

  /// No description provided for @loginErrorOffline.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Check your internet connection.'**
  String get loginErrorOffline;

  /// No description provided for @loginErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t log in. Please try again.'**
  String get loginErrorUnknown;

  /// No description provided for @signedOutExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session ended. Please log in again.'**
  String get signedOutExpired;

  /// No description provided for @signedOutDeviceReleased.
  ///
  /// In en, this message translates to:
  /// **'The administration released this phone. Log in again to bind it.'**
  String get signedOutDeviceReleased;

  /// No description provided for @signedOutNotRegistered.
  ///
  /// In en, this message translates to:
  /// **'You no longer have access to any building.'**
  String get signedOutNotRegistered;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning,'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon,'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening,'**
  String get greetingEvening;

  /// No description provided for @activeContract.
  ///
  /// In en, this message translates to:
  /// **'Active contract'**
  String get activeContract;

  /// No description provided for @changeContract.
  ///
  /// In en, this message translates to:
  /// **'Change contract · {count} contracts'**
  String changeContract(int count);

  /// No description provided for @myContracts.
  ///
  /// In en, this message translates to:
  /// **'My contracts'**
  String get myContracts;

  /// No description provided for @myContractsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose which one to view'**
  String get myContractsSubtitle;

  /// No description provided for @contractsBluetoothHint.
  ///
  /// In en, this message translates to:
  /// **'With Bluetooth you can open in any of your contracts: the app detects which one you\'re at.'**
  String get contractsBluetoothHint;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @myUnit.
  ///
  /// In en, this message translates to:
  /// **'My unit'**
  String get myUnit;

  /// No description provided for @myUnitSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Users and access log'**
  String get myUnitSubtitle;

  /// No description provided for @unitUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get unitUsers;

  /// No description provided for @accessLog.
  ///
  /// In en, this message translates to:
  /// **'Access log'**
  String get accessLog;

  /// No description provided for @memberAccesses.
  ///
  /// In en, this message translates to:
  /// **'Accesses'**
  String get memberAccesses;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All · {count}'**
  String filterAll(int count);

  /// No description provided for @filterSecondaries.
  ///
  /// In en, this message translates to:
  /// **'Secondaries'**
  String get filterSecondaries;

  /// No description provided for @filterEmployees.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get filterEmployees;

  /// No description provided for @memberYou.
  ///
  /// In en, this message translates to:
  /// **'{name} (you)'**
  String memberYou(String name);

  /// No description provided for @unitOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. My unit needs the internet.'**
  String get unitOffline;

  /// No description provided for @unitNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You can no longer manage this unit.'**
  String get unitNotAllowed;

  /// No description provided for @unitError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the unit.'**
  String get unitError;

  /// No description provided for @weekdayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get weekdayMon;

  /// No description provided for @weekdayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get weekdayTue;

  /// No description provided for @weekdayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get weekdayWed;

  /// No description provided for @weekdayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get weekdayThu;

  /// No description provided for @weekdayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get weekdayFri;

  /// No description provided for @weekdaySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get weekdaySat;

  /// No description provided for @weekdaySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get weekdaySun;

  /// No description provided for @addUser.
  ///
  /// In en, this message translates to:
  /// **'Add user'**
  String get addUser;

  /// No description provided for @lookupExisting.
  ///
  /// In en, this message translates to:
  /// **'Already uses Bluty: added with their name'**
  String get lookupExisting;

  /// No description provided for @lookupNew.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t use Bluty yet: type their name'**
  String get lookupNew;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameLabel;

  /// No description provided for @lookupAlreadyInUnit.
  ///
  /// In en, this message translates to:
  /// **'Already in this unit'**
  String get lookupAlreadyInUnit;

  /// No description provided for @roleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get roleLabel;

  /// No description provided for @scheduleLabel.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get scheduleLabel;

  /// No description provided for @scheduleAlways.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get scheduleAlways;

  /// No description provided for @scheduleScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get scheduleScheduled;

  /// No description provided for @slotsSecondary.
  ///
  /// In en, this message translates to:
  /// **'Secondary members left: {left} of {max}'**
  String slotsSecondary(int left, int max);

  /// No description provided for @slotsEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employees left: {left} of {max}'**
  String slotsEmployee(int left, int max);

  /// No description provided for @addToUnit.
  ///
  /// In en, this message translates to:
  /// **'Add to the unit'**
  String get addToUnit;

  /// No description provided for @addScheduleWindow.
  ///
  /// In en, this message translates to:
  /// **'Add hours'**
  String get addScheduleWindow;

  /// No description provided for @removeWindow.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeWindow;

  /// No description provided for @scheduleDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get scheduleDays;

  /// No description provided for @scheduleFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get scheduleFrom;

  /// No description provided for @scheduleTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get scheduleTo;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @scheduleNoDays.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one day'**
  String get scheduleNoDays;

  /// No description provided for @scheduleEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The end must be after the start'**
  String get scheduleEndBeforeStart;

  /// No description provided for @scheduleEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add at least one time window'**
  String get scheduleEmpty;

  /// No description provided for @addLimitReached.
  ///
  /// In en, this message translates to:
  /// **'No slots left for that role'**
  String get addLimitReached;

  /// No description provided for @addInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Check the number'**
  String get addInvalidPhone;

  /// No description provided for @addFullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Type their name'**
  String get addFullNameRequired;

  /// No description provided for @addInvalidSchedule.
  ///
  /// In en, this message translates to:
  /// **'Check the schedule'**
  String get addInvalidSchedule;

  /// No description provided for @addTooManyLookups.
  ///
  /// In en, this message translates to:
  /// **'Too many searches. Try again in a while.'**
  String get addTooManyLookups;

  /// No description provided for @addOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Try again.'**
  String get addOffline;

  /// No description provided for @addError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add them. Try again.'**
  String get addError;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get myProfile;

  /// No description provided for @myProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint / Face ID, language and session'**
  String get myProfileSubtitle;

  /// No description provided for @biometrics.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint / Face ID to open'**
  String get biometrics;

  /// No description provided for @biometricsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Asks for your fingerprint before each opening'**
  String get biometricsSubtitle;

  /// No description provided for @biometricsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your phone has no fingerprint or Face ID set up'**
  String get biometricsUnavailable;

  /// No description provided for @biometricsReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you to change this setting'**
  String get biometricsReason;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @appearanceSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get appearanceSystem;

  /// No description provided for @appearanceLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearanceLight;

  /// No description provided for @appearanceDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceDark;

  /// No description provided for @boundPhone.
  ///
  /// In en, this message translates to:
  /// **'Bound phone'**
  String get boundPhone;

  /// No description provided for @boundPhoneSince.
  ///
  /// In en, this message translates to:
  /// **'{name} · since {date}'**
  String boundPhoneSince(String name, DateTime date);

  /// No description provided for @boundPhoneSinceUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String boundPhoneSinceUnnamed(DateTime date);

  /// No description provided for @contractChangeError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the contract. Try again.'**
  String get contractChangeError;

  /// No description provided for @dataValid.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Up to date · valid less than a day more offline} =1{Up to date · valid 1 more day offline} other{Up to date · valid {days} more days offline}}'**
  String dataValid(int days);

  /// No description provided for @dataExpiring.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Your data expires in less than a day} =1{Your data expires in 1 day} other{Your data expires in {days} days}}'**
  String dataExpiring(int days);

  /// No description provided for @dataExpiringBody.
  ///
  /// In en, this message translates to:
  /// **'Update it with internet to keep opening over Bluetooth.'**
  String get dataExpiringBody;

  /// No description provided for @dataExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data expired'**
  String get dataExpiredTitle;

  /// No description provided for @dataExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{You haven\'t connected for 1 day. Connect to the internet to open over Bluetooth again.} other{You haven\'t connected for {days} days. Connect to the internet to open over Bluetooth again.}}'**
  String dataExpiredBody(int days);

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// No description provided for @updateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update. Check your connection.'**
  String get updateFailed;

  /// No description provided for @noUnits.
  ///
  /// In en, this message translates to:
  /// **'You don\'t belong to any unit.'**
  String get noUnits;

  /// No description provided for @suspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get suspended;

  /// No description provided for @rolePrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get rolePrimary;

  /// No description provided for @roleSecondary.
  ///
  /// In en, this message translates to:
  /// **'Secondary'**
  String get roleSecondary;

  /// No description provided for @roleEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get roleEmployee;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @profileError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your information.'**
  String get profileError;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get tabOpen;

  /// No description provided for @openTitle.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openTitle;

  /// No description provided for @openEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get openEnter;

  /// No description provided for @openLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get openLeave;

  /// No description provided for @openSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Finds the accesses nearby'**
  String get openSearchHint;

  /// No description provided for @openUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available until updated'**
  String get openUnavailable;

  /// No description provided for @byBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Over Bluetooth'**
  String get byBluetooth;

  /// No description provided for @openByInternet.
  ///
  /// In en, this message translates to:
  /// **'Open over the internet'**
  String get openByInternet;

  /// No description provided for @bluetoothNeededTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on Bluetooth'**
  String get bluetoothNeededTitle;

  /// No description provided for @bluetoothNeededBody.
  ///
  /// In en, this message translates to:
  /// **'Bluty uses it to talk to the gate, even without internet. It only looks for devices of your buildings.'**
  String get bluetoothNeededBody;

  /// No description provided for @bluetoothNeededAction.
  ///
  /// In en, this message translates to:
  /// **'Turn on Bluetooth'**
  String get bluetoothNeededAction;

  /// No description provided for @bluetoothNeededHint.
  ///
  /// In en, this message translates to:
  /// **'If you denied the permission, the button opens the phone\'s settings.'**
  String get bluetoothNeededHint;

  /// No description provided for @bluetoothUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This phone has no Bluetooth LE: it can open over the internet.'**
  String get bluetoothUnsupported;

  /// No description provided for @searchNameOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Name or phone'**
  String get searchNameOrPhone;

  /// No description provided for @filterAccesses.
  ///
  /// In en, this message translates to:
  /// **'Filter accesses'**
  String get filterAccesses;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearFilters;

  /// No description provided for @datesLabel.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get datesLabel;

  /// No description provided for @accessDate.
  ///
  /// In en, this message translates to:
  /// **'{date}'**
  String accessDate(DateTime date);

  /// No description provided for @directionLabel.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get directionLabel;

  /// No description provided for @directionAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get directionAll;

  /// No description provided for @directionEntries.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get directionEntries;

  /// No description provided for @directionExits.
  ///
  /// In en, this message translates to:
  /// **'Exits'**
  String get directionExits;

  /// No description provided for @resultLabel.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get resultLabel;

  /// No description provided for @resultAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get resultAll;

  /// No description provided for @resultGranted.
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get resultGranted;

  /// No description provided for @resultDenied.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get resultDenied;

  /// No description provided for @resultFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get resultFailed;

  /// No description provided for @gateLabel.
  ///
  /// In en, this message translates to:
  /// **'Gate'**
  String get gateLabel;

  /// No description provided for @allGates.
  ///
  /// In en, this message translates to:
  /// **'All gates'**
  String get allGates;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get applyFilters;

  /// No description provided for @dayToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dayToday;

  /// No description provided for @dayYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dayYesterday;

  /// No description provided for @dayHeader.
  ///
  /// In en, this message translates to:
  /// **'{date}'**
  String dayHeader(DateTime date);

  /// No description provided for @accessTime.
  ///
  /// In en, this message translates to:
  /// **'{time}'**
  String accessTime(DateTime time);

  /// No description provided for @accessWhenToday.
  ///
  /// In en, this message translates to:
  /// **'Today, {time}'**
  String accessWhenToday(DateTime time);

  /// No description provided for @accessWhenYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday, {time}'**
  String accessWhenYesterday(DateTime time);

  /// No description provided for @accessWhen.
  ///
  /// In en, this message translates to:
  /// **'{date}, {time}'**
  String accessWhen(DateTime date, DateTime time);

  /// No description provided for @directionEntry.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get directionEntry;

  /// No description provided for @directionExit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get directionExit;

  /// No description provided for @channelBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth'**
  String get channelBluetooth;

  /// No description provided for @channelInternet.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get channelInternet;

  /// No description provided for @accessGranted.
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get accessGranted;

  /// No description provided for @accessDenied.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get accessDenied;

  /// No description provided for @accessFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get accessFailed;

  /// No description provided for @accessUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get accessUnknown;

  /// No description provided for @reasonGateNotInContract.
  ///
  /// In en, this message translates to:
  /// **'The gate isn\'t the building\'s'**
  String get reasonGateNotInContract;

  /// No description provided for @reasonMembershipDeleted.
  ///
  /// In en, this message translates to:
  /// **'No longer in the unit'**
  String get reasonMembershipDeleted;

  /// No description provided for @reasonMembershipNotYetValid.
  ///
  /// In en, this message translates to:
  /// **'Their access hasn\'t started yet'**
  String get reasonMembershipNotYetValid;

  /// No description provided for @reasonMembershipExpired.
  ///
  /// In en, this message translates to:
  /// **'Their access expired'**
  String get reasonMembershipExpired;

  /// No description provided for @reasonInvalidChannel.
  ///
  /// In en, this message translates to:
  /// **'Way not allowed'**
  String get reasonInvalidChannel;

  /// No description provided for @reasonInvalidRole.
  ///
  /// In en, this message translates to:
  /// **'Role without access'**
  String get reasonInvalidRole;

  /// No description provided for @reasonInvalidScheduleMode.
  ///
  /// In en, this message translates to:
  /// **'Invalid schedule'**
  String get reasonInvalidScheduleMode;

  /// No description provided for @reasonMembershipSuspended.
  ///
  /// In en, this message translates to:
  /// **'User suspended'**
  String get reasonMembershipSuspended;

  /// No description provided for @reasonServiceRestricted.
  ///
  /// In en, this message translates to:
  /// **'Opening restricted'**
  String get reasonServiceRestricted;

  /// No description provided for @reasonGateRestricted.
  ///
  /// In en, this message translates to:
  /// **'Gate restricted'**
  String get reasonGateRestricted;

  /// No description provided for @reasonOutsideSchedule.
  ///
  /// In en, this message translates to:
  /// **'Outside their schedule'**
  String get reasonOutsideSchedule;

  /// No description provided for @reasonSyncExpired.
  ///
  /// In en, this message translates to:
  /// **'Data expired'**
  String get reasonSyncExpired;

  /// No description provided for @reasonBluetoothFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect over Bluetooth'**
  String get reasonBluetoothFailed;

  /// No description provided for @reasonControllerRejected.
  ///
  /// In en, this message translates to:
  /// **'The gate refused it'**
  String get reasonControllerRejected;

  /// No description provided for @reasonTimeout.
  ///
  /// In en, this message translates to:
  /// **'No answer'**
  String get reasonTimeout;

  /// No description provided for @reasonActuatorUnreachable.
  ///
  /// In en, this message translates to:
  /// **'The gate\'s actuator didn\'t answer'**
  String get reasonActuatorUnreachable;

  /// No description provided for @reasonActuatorRejected.
  ///
  /// In en, this message translates to:
  /// **'The gate\'s actuator refused it'**
  String get reasonActuatorRejected;

  /// No description provided for @reasonUnknownTimeZone.
  ///
  /// In en, this message translates to:
  /// **'Time zone not recognised'**
  String get reasonUnknownTimeZone;

  /// No description provided for @reasonNotInSyncedData.
  ///
  /// In en, this message translates to:
  /// **'Data missing in the app'**
  String get reasonNotInSyncedData;

  /// No description provided for @reasonMissingKey.
  ///
  /// In en, this message translates to:
  /// **'The gate\'s key was missing'**
  String get reasonMissingKey;

  /// No description provided for @reasonInvalidKey.
  ///
  /// In en, this message translates to:
  /// **'The gate\'s key wasn\'t valid'**
  String get reasonInvalidKey;

  /// No description provided for @detailPerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get detailPerson;

  /// No description provided for @detailChannel.
  ///
  /// In en, this message translates to:
  /// **'Via'**
  String get detailChannel;

  /// No description provided for @detailWhen.
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get detailWhen;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @noAccesses.
  ///
  /// In en, this message translates to:
  /// **'No accesses yet.'**
  String get noAccesses;

  /// No description provided for @noAccessesFiltered.
  ///
  /// In en, this message translates to:
  /// **'No accesses match these filters.'**
  String get noAccessesFiltered;

  /// No description provided for @accessesMoreError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more.'**
  String get accessesMoreError;

  /// No description provided for @accessesRefreshError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh the log.'**
  String get accessesRefreshError;

  /// No description provided for @editUser.
  ///
  /// In en, this message translates to:
  /// **'Edit user'**
  String get editUser;

  /// No description provided for @scheduleEmptyKeepsSaved.
  ///
  /// In en, this message translates to:
  /// **'Add at least one window. Until then, the saved hours still apply.'**
  String get scheduleEmptyKeepsSaved;

  /// No description provided for @memberPhoneRole.
  ///
  /// In en, this message translates to:
  /// **'{phone} · {role}'**
  String memberPhoneRole(String phone, String role);

  /// No description provided for @suspendUser.
  ///
  /// In en, this message translates to:
  /// **'Suspend'**
  String get suspendUser;

  /// No description provided for @reactivateUser.
  ///
  /// In en, this message translates to:
  /// **'Reactivate'**
  String get reactivateUser;

  /// No description provided for @removeUser.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeUser;

  /// No description provided for @removeUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removeUserTitle(String name);

  /// No description provided for @removeUserBody.
  ///
  /// In en, this message translates to:
  /// **'They won\'t be able to open the unit\'s gates anymore.'**
  String get removeUserBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @suspendedByAdministration.
  ///
  /// In en, this message translates to:
  /// **'Suspended by the administration'**
  String get suspendedByAdministration;

  /// No description provided for @restrictedByAdministration.
  ///
  /// In en, this message translates to:
  /// **'Restricted by the administration'**
  String get restrictedByAdministration;

  /// No description provided for @remoteOpen.
  ///
  /// In en, this message translates to:
  /// **'Opening over the internet'**
  String get remoteOpen;

  /// No description provided for @bleOpen.
  ///
  /// In en, this message translates to:
  /// **'Opening over Bluetooth'**
  String get bleOpen;

  /// No description provided for @gatesSection.
  ///
  /// In en, this message translates to:
  /// **'Gates'**
  String get gatesSection;

  /// No description provided for @openingSection.
  ///
  /// In en, this message translates to:
  /// **'Ways of opening'**
  String get openingSection;

  /// No description provided for @accessesError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load their accesses.'**
  String get accessesError;

  /// No description provided for @noGates.
  ///
  /// In en, this message translates to:
  /// **'The building has no gates yet.'**
  String get noGates;

  /// No description provided for @editSetByAdministration.
  ///
  /// In en, this message translates to:
  /// **'The administration set this; only it can change it.'**
  String get editSetByAdministration;

  /// No description provided for @editNotManageable.
  ///
  /// In en, this message translates to:
  /// **'Only the administration manages primary members.'**
  String get editNotManageable;

  /// No description provided for @editOutOfDate.
  ///
  /// In en, this message translates to:
  /// **'It had already changed. Go back and try again.'**
  String get editOutOfDate;

  /// No description provided for @editNotFound.
  ///
  /// In en, this message translates to:
  /// **'They\'re no longer in the unit.'**
  String get editNotFound;

  /// No description provided for @editError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the change. Try again.'**
  String get editError;

  /// No description provided for @scanSearching.
  ///
  /// In en, this message translates to:
  /// **'Looking for accesses nearby…'**
  String get scanSearching;

  /// No description provided for @scanGetCloser.
  ///
  /// In en, this message translates to:
  /// **'Get closer to the entrance'**
  String get scanGetCloser;

  /// No description provided for @scanFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No access available nearby} =1{1 access near you} other{{count} accesses near you}}'**
  String scanFound(int count);

  /// No description provided for @scanSearchAgain.
  ///
  /// In en, this message translates to:
  /// **'Search again'**
  String get scanSearchAgain;

  /// No description provided for @scanOnlyDetected.
  ///
  /// In en, this message translates to:
  /// **'Only accesses of the controllers detected'**
  String get scanOnlyDetected;

  /// No description provided for @scanNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'No accesses nearby'**
  String get scanNoneTitle;

  /// No description provided for @scanNoneBody.
  ///
  /// In en, this message translates to:
  /// **'We found no controllers of your contracts. Get closer to the entrance and try again.'**
  String get scanNoneBody;

  /// No description provided for @signalStrong.
  ///
  /// In en, this message translates to:
  /// **'strong signal'**
  String get signalStrong;

  /// No description provided for @signalMedium.
  ///
  /// In en, this message translates to:
  /// **'medium signal'**
  String get signalMedium;

  /// No description provided for @signalWeak.
  ///
  /// In en, this message translates to:
  /// **'weak signal'**
  String get signalWeak;

  /// No description provided for @gateEntry.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get gateEntry;

  /// No description provided for @gateExit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get gateExit;

  /// No description provided for @gateTypeVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get gateTypeVehicle;

  /// No description provided for @gateTypePedestrian.
  ///
  /// In en, this message translates to:
  /// **'Pedestrian'**
  String get gateTypePedestrian;

  /// No description provided for @openGate.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openGate;

  /// No description provided for @deniedRestrictedByBuilding.
  ///
  /// In en, this message translates to:
  /// **'Restricted by the building'**
  String get deniedRestrictedByBuilding;

  /// No description provided for @deniedRestrictedForUnit.
  ///
  /// In en, this message translates to:
  /// **'Restricted for your unit'**
  String get deniedRestrictedForUnit;

  /// No description provided for @deniedRestrictedForYou.
  ///
  /// In en, this message translates to:
  /// **'Restricted for you'**
  String get deniedRestrictedForYou;

  /// No description provided for @deniedRestricted.
  ///
  /// In en, this message translates to:
  /// **'Restricted'**
  String get deniedRestricted;

  /// No description provided for @deniedBluetoothRestricted.
  ///
  /// In en, this message translates to:
  /// **'Opening over Bluetooth restricted'**
  String get deniedBluetoothRestricted;

  /// No description provided for @deniedSuspended.
  ///
  /// In en, this message translates to:
  /// **'Access suspended'**
  String get deniedSuspended;

  /// No description provided for @deniedOutsideSchedule.
  ///
  /// In en, this message translates to:
  /// **'Outside your schedule'**
  String get deniedOutsideSchedule;

  /// No description provided for @deniedSyncExpired.
  ///
  /// In en, this message translates to:
  /// **'Update your data to open'**
  String get deniedSyncExpired;

  /// No description provided for @deniedUpdateApp.
  ///
  /// In en, this message translates to:
  /// **'Update the app to open'**
  String get deniedUpdateApp;

  /// No description provided for @deniedNoAccess.
  ///
  /// In en, this message translates to:
  /// **'No access'**
  String get deniedNoAccess;

  /// No description provided for @simulateControllers.
  ///
  /// In en, this message translates to:
  /// **'Simulate controllers'**
  String get simulateControllers;

  /// No description provided for @simulateControllersHint.
  ///
  /// In en, this message translates to:
  /// **'Dev only: opens without a real controller'**
  String get simulateControllersHint;

  /// No description provided for @openingConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get openingConnecting;

  /// No description provided for @openingKeepClose.
  ///
  /// In en, this message translates to:
  /// **'Keep the phone close to the gate'**
  String get openingKeepClose;

  /// No description provided for @openingStepFound.
  ///
  /// In en, this message translates to:
  /// **'Controller found'**
  String get openingStepFound;

  /// No description provided for @openingStepConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting over Bluetooth'**
  String get openingStepConnecting;

  /// No description provided for @openingStepVerifying.
  ///
  /// In en, this message translates to:
  /// **'Checking access'**
  String get openingStepVerifying;

  /// No description provided for @openingWorksOffline.
  ///
  /// In en, this message translates to:
  /// **'Works without internet'**
  String get openingWorksOffline;

  /// No description provided for @openingBiometricReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you to open'**
  String get openingBiometricReason;

  /// No description provided for @openedTitle.
  ///
  /// In en, this message translates to:
  /// **'Door open!'**
  String get openedTitle;

  /// No description provided for @openedToday.
  ///
  /// In en, this message translates to:
  /// **'{contract} · today {time}'**
  String openedToday(String contract, String time);

  /// No description provided for @openedByBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Opened over Bluetooth'**
  String get openedByBluetooth;

  /// No description provided for @openedDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get openedDone;

  /// No description provided for @backHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backHome;

  /// No description provided for @deniedScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Outside your schedule'**
  String get deniedScheduleTitle;

  /// No description provided for @deniedScheduleToday.
  ///
  /// In en, this message translates to:
  /// **'You can open this door again today at {time}.'**
  String deniedScheduleToday(String time);

  /// No description provided for @deniedScheduleTomorrow.
  ///
  /// In en, this message translates to:
  /// **'You can open this door again tomorrow at {time}.'**
  String deniedScheduleTomorrow(String time);

  /// No description provided for @deniedScheduleOn.
  ///
  /// In en, this message translates to:
  /// **'You can open this door again on {day} at {time}.'**
  String deniedScheduleOn(String day, String time);

  /// No description provided for @deniedScheduleNone.
  ///
  /// In en, this message translates to:
  /// **'You have no schedule to open this door.'**
  String get deniedScheduleNone;

  /// No description provided for @yourSchedule.
  ///
  /// In en, this message translates to:
  /// **'YOUR SCHEDULE'**
  String get yourSchedule;

  /// No description provided for @deniedSuspendedTitle.
  ///
  /// In en, this message translates to:
  /// **'Access suspended'**
  String get deniedSuspendedTitle;

  /// No description provided for @deniedSuspendedBody.
  ///
  /// In en, this message translates to:
  /// **'Your access in {unit} is suspended. To get it back, talk to the building\'s administration.'**
  String deniedSuspendedBody(String unit);

  /// No description provided for @deniedRestrictedTitle.
  ///
  /// In en, this message translates to:
  /// **'Door restricted'**
  String get deniedRestrictedTitle;

  /// No description provided for @deniedRestrictedBuildingBody.
  ///
  /// In en, this message translates to:
  /// **'The building\'s administration restricted this door.'**
  String get deniedRestrictedBuildingBody;

  /// No description provided for @deniedRestrictedUnitBody.
  ///
  /// In en, this message translates to:
  /// **'The building\'s administration restricted this door for your unit.'**
  String get deniedRestrictedUnitBody;

  /// No description provided for @deniedRestrictedYouBody.
  ///
  /// In en, this message translates to:
  /// **'This door is restricted for you.'**
  String get deniedRestrictedYouBody;

  /// No description provided for @deniedBluetoothBody.
  ///
  /// In en, this message translates to:
  /// **'Your access doesn\'t allow opening over Bluetooth.'**
  String get deniedBluetoothBody;

  /// No description provided for @deniedRestrictedWho.
  ///
  /// In en, this message translates to:
  /// **'Who can change it: the administration (if your unit\'s primary member restricted it, they can).'**
  String get deniedRestrictedWho;

  /// No description provided for @deniedGenericTitle.
  ///
  /// In en, this message translates to:
  /// **'You can\'t open this door'**
  String get deniedGenericTitle;

  /// No description provided for @failedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open'**
  String get failedTitle;

  /// No description provided for @failedNotConnected.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t connect to the controller. Get closer to the gate and try again.'**
  String get failedNotConnected;

  /// No description provided for @failedNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'The controller didn\'t answer. The gate may have opened anyway: check before trying again.'**
  String get failedNoAnswer;

  /// No description provided for @failedRejected.
  ///
  /// In en, this message translates to:
  /// **'The controller refused to open. Update your data and try again.'**
  String get failedRejected;

  /// No description provided for @openInternetHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the door to open'**
  String get openInternetHint;

  /// No description provided for @byInternet.
  ///
  /// In en, this message translates to:
  /// **'Over the internet'**
  String get byInternet;

  /// No description provided for @remoteGatesNone.
  ///
  /// In en, this message translates to:
  /// **'No doors to open yet. Update your data with internet.'**
  String get remoteGatesNone;

  /// No description provided for @remoteGatesGreyHint.
  ///
  /// In en, this message translates to:
  /// **'Doors in grey look blocked: it\'s confirmed when you open.'**
  String get remoteGatesGreyHint;

  /// No description provided for @deniedInternetRestricted.
  ///
  /// In en, this message translates to:
  /// **'Opening over the internet restricted'**
  String get deniedInternetRestricted;

  /// No description provided for @remoteOpeningWaiting.
  ///
  /// In en, this message translates to:
  /// **'Opening…'**
  String get remoteOpeningWaiting;

  /// No description provided for @remoteOpeningWaitingBody.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the gate to answer. It can take a few seconds.'**
  String get remoteOpeningWaitingBody;

  /// No description provided for @openedByInternet.
  ///
  /// In en, this message translates to:
  /// **'Opened over the internet'**
  String get openedByInternet;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @openOverBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Open over Bluetooth'**
  String get openOverBluetooth;

  /// No description provided for @remoteDeniedNotInContract.
  ///
  /// In en, this message translates to:
  /// **'This door isn\'t part of your contract any more.'**
  String get remoteDeniedNotInContract;

  /// No description provided for @remoteDeniedDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your access to this building was removed.'**
  String get remoteDeniedDeleted;

  /// No description provided for @remoteDeniedSuspended.
  ///
  /// In en, this message translates to:
  /// **'Your access is suspended. To get it back, talk to the building\'s administration.'**
  String get remoteDeniedSuspended;

  /// No description provided for @remoteDeniedNotYetValid.
  ///
  /// In en, this message translates to:
  /// **'Your access hasn\'t started yet.'**
  String get remoteDeniedNotYetValid;

  /// No description provided for @remoteDeniedExpired.
  ///
  /// In en, this message translates to:
  /// **'Your access has expired. Talk to the building\'s administration.'**
  String get remoteDeniedExpired;

  /// No description provided for @remoteDeniedChannel.
  ///
  /// In en, this message translates to:
  /// **'This door can\'t be opened over the internet.'**
  String get remoteDeniedChannel;

  /// No description provided for @remoteDeniedInternetBody.
  ///
  /// In en, this message translates to:
  /// **'Your access doesn\'t allow opening over the internet.'**
  String get remoteDeniedInternetBody;

  /// No description provided for @remoteDeniedGateRestricted.
  ///
  /// In en, this message translates to:
  /// **'This door is restricted for you right now.'**
  String get remoteDeniedGateRestricted;

  /// No description provided for @remoteDeniedOutsideSchedule.
  ///
  /// In en, this message translates to:
  /// **'You\'re outside your schedule for this door.'**
  String get remoteDeniedOutsideSchedule;

  /// No description provided for @remoteDeniedOther.
  ///
  /// In en, this message translates to:
  /// **'The building\'s rules don\'t allow it right now.'**
  String get remoteDeniedOther;

  /// No description provided for @remoteOfflineControllerTitle.
  ///
  /// In en, this message translates to:
  /// **'The gate isn\'t connected'**
  String get remoteOfflineControllerTitle;

  /// No description provided for @remoteOfflineControllerBody.
  ///
  /// In en, this message translates to:
  /// **'Its controller isn\'t online right now. If you\'re near the gate, open it over Bluetooth.'**
  String get remoteOfflineControllerBody;

  /// No description provided for @remoteFailedTimeout.
  ///
  /// In en, this message translates to:
  /// **'The gate didn\'t answer in time. It may have opened anyway: check before trying again.'**
  String get remoteFailedTimeout;

  /// No description provided for @remoteFailedUnreachable.
  ///
  /// In en, this message translates to:
  /// **'The controller couldn\'t reach the gate\'s actuator. Try again, or tell the administration.'**
  String get remoteFailedUnreachable;

  /// No description provided for @remoteFailedRejected.
  ///
  /// In en, this message translates to:
  /// **'The gate\'s actuator refused to open. Try again, or tell the administration.'**
  String get remoteFailedRejected;

  /// No description provided for @remoteFailedUnknown.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t confirm what happened. Check the gate before trying again.'**
  String get remoteFailedUnknown;

  /// No description provided for @remoteOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'You need internet'**
  String get remoteOfflineTitle;

  /// No description provided for @remoteOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t reach the server. Connect and retry, or open over Bluetooth if you\'re near the gate.'**
  String get remoteOfflineBody;

  /// No description provided for @remoteErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the opening'**
  String get remoteErrorTitle;

  /// No description provided for @remoteErrorMembership.
  ///
  /// In en, this message translates to:
  /// **'This access isn\'t yours any more. Update your data.'**
  String get remoteErrorMembership;

  /// No description provided for @remoteErrorGate.
  ///
  /// In en, this message translates to:
  /// **'This door no longer exists in your contract. Update your data.'**
  String get remoteErrorGate;

  /// No description provided for @remoteErrorDevice.
  ///
  /// In en, this message translates to:
  /// **'Your account is now linked to another phone. Sign in again on this one to use it.'**
  String get remoteErrorDevice;

  /// No description provided for @remoteErrorEventId.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong with this attempt. Try again.'**
  String get remoteErrorEventId;

  /// No description provided for @remoteErrorTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts in a short time. Wait a minute and retry.'**
  String get remoteErrorTooMany;

  /// No description provided for @remoteErrorUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Retry in a moment.'**
  String get remoteErrorUnexpected;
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
