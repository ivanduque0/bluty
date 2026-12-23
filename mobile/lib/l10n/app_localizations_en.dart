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
  String get activeContract => 'Active contract';

  @override
  String changeContract(int count) {
    return 'Change contract · $count contracts';
  }

  @override
  String get myContracts => 'My contracts';

  @override
  String get myContractsSubtitle => 'Choose which one to view';

  @override
  String get contractsBluetoothHint =>
      'With Bluetooth you can open in any of your contracts: the app detects which one you\'re at.';

  @override
  String get back => 'Back';

  @override
  String get myUnit => 'My unit';

  @override
  String get myUnitSubtitle => 'Users and access log';

  @override
  String get unitUsers => 'Users';

  @override
  String get accessLog => 'Access log';

  @override
  String get memberAccesses => 'Accesses';

  @override
  String filterAll(int count) {
    return 'All · $count';
  }

  @override
  String get filterSecondaries => 'Secondaries';

  @override
  String get filterEmployees => 'Employees';

  @override
  String memberYou(String name) {
    return '$name (you)';
  }

  @override
  String get unitOffline => 'No connection. My unit needs the internet.';

  @override
  String get unitNotAllowed => 'You can no longer manage this unit.';

  @override
  String get unitError => 'Couldn\'t load the unit.';

  @override
  String get weekdayMon => 'Mon';

  @override
  String get weekdayTue => 'Tue';

  @override
  String get weekdayWed => 'Wed';

  @override
  String get weekdayThu => 'Thu';

  @override
  String get weekdayFri => 'Fri';

  @override
  String get weekdaySat => 'Sat';

  @override
  String get weekdaySun => 'Sun';

  @override
  String get addUser => 'Add user';

  @override
  String get lookupExisting => 'Already uses Bluty: added with their name';

  @override
  String get lookupNew => 'Doesn\'t use Bluty yet: type their name';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get lookupAlreadyInUnit => 'Already in this unit';

  @override
  String get roleLabel => 'Role';

  @override
  String get scheduleLabel => 'Schedule';

  @override
  String get scheduleAlways => 'Always';

  @override
  String get scheduleScheduled => 'Scheduled';

  @override
  String slotsSecondary(int left, int max) {
    return 'Secondary members left: $left of $max';
  }

  @override
  String slotsEmployee(int left, int max) {
    return 'Employees left: $left of $max';
  }

  @override
  String get addToUnit => 'Add to the unit';

  @override
  String get addScheduleWindow => 'Add hours';

  @override
  String get removeWindow => 'Remove';

  @override
  String get scheduleDays => 'Days';

  @override
  String get scheduleFrom => 'From';

  @override
  String get scheduleTo => 'To';

  @override
  String get save => 'Save';

  @override
  String get scheduleNoDays => 'Choose at least one day';

  @override
  String get scheduleEndBeforeStart => 'The end must be after the start';

  @override
  String get scheduleEmpty => 'Add at least one time window';

  @override
  String get addLimitReached => 'No slots left for that role';

  @override
  String get addInvalidPhone => 'Check the number';

  @override
  String get addFullNameRequired => 'Type their name';

  @override
  String get addInvalidSchedule => 'Check the schedule';

  @override
  String get addTooManyLookups => 'Too many searches. Try again in a while.';

  @override
  String get addOffline => 'No connection. Try again.';

  @override
  String get addError => 'Couldn\'t add them. Try again.';

  @override
  String get myProfile => 'My profile';

  @override
  String get myProfileSubtitle => 'Fingerprint / Face ID, language and session';

  @override
  String get biometrics => 'Fingerprint / Face ID to open';

  @override
  String get biometricsSubtitle =>
      'Asks for your fingerprint before each opening';

  @override
  String get biometricsUnavailable =>
      'Your phone has no fingerprint or Face ID set up';

  @override
  String get biometricsReason => 'Confirm it\'s you to change this setting';

  @override
  String get language => 'Language';

  @override
  String get appearance => 'Appearance';

  @override
  String get appearanceSystem => 'System';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get boundPhone => 'Bound phone';

  @override
  String boundPhoneSince(String name, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$name · since $dateString';
  }

  @override
  String boundPhoneSinceUnnamed(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Since $dateString';
  }

  @override
  String get contractChangeError => 'Couldn\'t change the contract. Try again.';

  @override
  String dataValid(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Up to date · valid $days more days offline',
      one: 'Up to date · valid 1 more day offline',
      zero: 'Up to date · valid less than a day more offline',
    );
    return '$_temp0';
  }

  @override
  String dataExpiring(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Your data expires in $days days',
      one: 'Your data expires in 1 day',
      zero: 'Your data expires in less than a day',
    );
    return '$_temp0';
  }

  @override
  String get dataExpiringBody =>
      'Update it with internet to keep opening over Bluetooth.';

  @override
  String get dataExpiredTitle => 'Your data expired';

  @override
  String dataExpiredBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'You haven\'t connected for $days days. Connect to the internet to open over Bluetooth again.',
      one: 'You haven\'t connected for 1 day. Connect to the internet to open over Bluetooth again.',
    );
    return '$_temp0';
  }

  @override
  String get updateNow => 'Update now';

  @override
  String get updateFailed => 'Couldn\'t update. Check your connection.';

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
  String get tabHome => 'Home';

  @override
  String get tabOpen => 'Open';

  @override
  String get openTitle => 'Open';

  @override
  String get openEnter => 'Enter';

  @override
  String get openLeave => 'Leave';

  @override
  String get openSearchHint => 'Finds the accesses nearby';

  @override
  String get openUnavailable => 'Not available until updated';

  @override
  String get byBluetooth => 'Over Bluetooth';

  @override
  String get openByInternet => 'Open over the internet';

  @override
  String get bluetoothNeededTitle => 'Turn on Bluetooth';

  @override
  String get bluetoothNeededBody =>
      'Bluty uses it to talk to the gate, even without internet. It only looks for devices of your buildings.';

  @override
  String get bluetoothNeededAction => 'Turn on Bluetooth';

  @override
  String get bluetoothNeededHint =>
      'If you denied the permission, the button opens the phone\'s settings.';

  @override
  String get bluetoothUnsupported =>
      'This phone has no Bluetooth LE: it can open over the internet.';

  @override
  String get searchNameOrPhone => 'Name or phone';

  @override
  String get filterAccesses => 'Filter accesses';

  @override
  String get clearFilters => 'Clear';

  @override
  String get datesLabel => 'Dates';

  @override
  String accessDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get directionLabel => 'Direction';

  @override
  String get directionAll => 'All';

  @override
  String get directionEntries => 'Entries';

  @override
  String get directionExits => 'Exits';

  @override
  String get resultLabel => 'Result';

  @override
  String get resultAll => 'All';

  @override
  String get resultGranted => 'Opened';

  @override
  String get resultDenied => 'Denied';

  @override
  String get resultFailed => 'Failed';

  @override
  String get gateLabel => 'Gate';

  @override
  String get allGates => 'All gates';

  @override
  String get applyFilters => 'Apply filters';

  @override
  String get dayToday => 'Today';

  @override
  String get dayYesterday => 'Yesterday';

  @override
  String dayHeader(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMEd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String accessTime(DateTime time) {
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return '$timeString';
  }

  @override
  String accessWhenToday(DateTime time) {
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return 'Today, $timeString';
  }

  @override
  String accessWhenYesterday(DateTime time) {
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return 'Yesterday, $timeString';
  }

  @override
  String accessWhen(DateTime date, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return '$dateString, $timeString';
  }

  @override
  String get directionEntry => 'Entry';

  @override
  String get directionExit => 'Exit';

  @override
  String get channelBluetooth => 'Bluetooth';

  @override
  String get channelInternet => 'Internet';

  @override
  String get accessGranted => 'Opened';

  @override
  String get accessDenied => 'Denied';

  @override
  String get accessFailed => 'Failed';

  @override
  String get accessUnknown => 'Unknown';

  @override
  String get reasonGateNotInContract => 'The gate isn\'t the building\'s';

  @override
  String get reasonMembershipDeleted => 'No longer in the unit';

  @override
  String get reasonMembershipNotYetValid => 'Their access hasn\'t started yet';

  @override
  String get reasonMembershipExpired => 'Their access expired';

  @override
  String get reasonInvalidChannel => 'Way not allowed';

  @override
  String get reasonInvalidRole => 'Role without access';

  @override
  String get reasonInvalidScheduleMode => 'Invalid schedule';

  @override
  String get reasonMembershipSuspended => 'User suspended';

  @override
  String get reasonServiceRestricted => 'Opening restricted';

  @override
  String get reasonGateRestricted => 'Gate restricted';

  @override
  String get reasonOutsideSchedule => 'Outside their schedule';

  @override
  String get reasonSyncExpired => 'Data expired';

  @override
  String get reasonBluetoothFailed => 'Couldn\'t connect over Bluetooth';

  @override
  String get reasonControllerRejected => 'The gate refused it';

  @override
  String get reasonTimeout => 'No answer';

  @override
  String get reasonActuatorUnreachable => 'The gate\'s actuator didn\'t answer';

  @override
  String get reasonActuatorRejected => 'The gate\'s actuator refused it';

  @override
  String get reasonUnknownTimeZone => 'Time zone not recognised';

  @override
  String get reasonNotInSyncedData => 'Data missing in the app';

  @override
  String get reasonMissingKey => 'The gate\'s key was missing';

  @override
  String get reasonInvalidKey => 'The gate\'s key wasn\'t valid';

  @override
  String get detailPerson => 'Person';

  @override
  String get detailChannel => 'Via';

  @override
  String get detailWhen => 'Date and time';

  @override
  String get close => 'Close';

  @override
  String get noAccesses => 'No accesses yet.';

  @override
  String get noAccessesFiltered => 'No accesses match these filters.';

  @override
  String get accessesMoreError => 'Couldn\'t load more.';

  @override
  String get accessesRefreshError => 'Couldn\'t refresh the log.';

  @override
  String get editUser => 'Edit user';

  @override
  String get scheduleEmptyKeepsSaved =>
      'Add at least one window. Until then, the saved hours still apply.';

  @override
  String memberPhoneRole(String phone, String role) {
    return '$phone · $role';
  }

  @override
  String get suspendUser => 'Suspend';

  @override
  String get reactivateUser => 'Reactivate';

  @override
  String get removeUser => 'Remove';

  @override
  String removeUserTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get removeUserBody =>
      'They won\'t be able to open the unit\'s gates anymore.';

  @override
  String get cancel => 'Cancel';

  @override
  String get suspendedByAdministration => 'Suspended by the administration';

  @override
  String get restrictedByAdministration => 'Restricted by the administration';

  @override
  String get remoteOpen => 'Opening over the internet';

  @override
  String get bleOpen => 'Opening over Bluetooth';

  @override
  String get gatesSection => 'Gates';

  @override
  String get openingSection => 'Ways of opening';

  @override
  String get accessesError => 'Couldn\'t load their accesses.';

  @override
  String get noGates => 'The building has no gates yet.';

  @override
  String get editSetByAdministration =>
      'The administration set this; only it can change it.';

  @override
  String get editNotManageable =>
      'Only the administration manages primary members.';

  @override
  String get editOutOfDate => 'It had already changed. Go back and try again.';

  @override
  String get editNotFound => 'They\'re no longer in the unit.';

  @override
  String get editError => 'Couldn\'t save the change. Try again.';

  @override
  String get scanSearching => 'Looking for accesses nearby…';

  @override
  String get scanGetCloser => 'Get closer to the entrance';

  @override
  String scanFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count accesses near you',
      one: '1 access near you',
      zero: 'No access available nearby',
    );
    return '$_temp0';
  }

  @override
  String get scanSearchAgain => 'Search again';

  @override
  String get scanOnlyDetected => 'Only accesses of the controllers detected';

  @override
  String get scanNoneTitle => 'No accesses nearby';

  @override
  String get scanNoneBody =>
      'We found no controllers of your contracts. Get closer to the entrance and try again.';

  @override
  String get signalStrong => 'strong signal';

  @override
  String get signalMedium => 'medium signal';

  @override
  String get signalWeak => 'weak signal';

  @override
  String get gateEntry => 'Entry';

  @override
  String get gateExit => 'Exit';

  @override
  String get gateTypeVehicle => 'Vehicle';

  @override
  String get gateTypePedestrian => 'Pedestrian';

  @override
  String get openGate => 'Open';

  @override
  String get deniedRestrictedByBuilding => 'Restricted by the building';

  @override
  String get deniedRestrictedForUnit => 'Restricted for your unit';

  @override
  String get deniedRestrictedForYou => 'Restricted for you';

  @override
  String get deniedRestricted => 'Restricted';

  @override
  String get deniedBluetoothRestricted => 'Opening over Bluetooth restricted';

  @override
  String get deniedSuspended => 'Access suspended';

  @override
  String get deniedOutsideSchedule => 'Outside your schedule';

  @override
  String get deniedSyncExpired => 'Update your data to open';

  @override
  String get deniedUpdateApp => 'Update the app to open';

  @override
  String get deniedNoAccess => 'No access';

  @override
  String get simulateControllers => 'Simulate controllers';

  @override
  String get simulateControllersHint =>
      'Dev only: opens without a real controller';

  @override
  String get openingConnecting => 'Connecting…';

  @override
  String get openingKeepClose => 'Keep the phone close to the gate';

  @override
  String get openingStepFound => 'Controller found';

  @override
  String get openingStepConnecting => 'Connecting over Bluetooth';

  @override
  String get openingStepVerifying => 'Checking access';

  @override
  String get openingWorksOffline => 'Works without internet';

  @override
  String get openingBiometricReason => 'Confirm it\'s you to open';

  @override
  String get openedTitle => 'Door open!';

  @override
  String openedToday(String contract, String time) {
    return '$contract · today $time';
  }

  @override
  String get openedByBluetooth => 'Opened over Bluetooth';

  @override
  String get openedDone => 'Done';

  @override
  String get backHome => 'Back to home';

  @override
  String get deniedScheduleTitle => 'Outside your schedule';

  @override
  String deniedScheduleToday(String time) {
    return 'You can open this door again today at $time.';
  }

  @override
  String deniedScheduleTomorrow(String time) {
    return 'You can open this door again tomorrow at $time.';
  }

  @override
  String deniedScheduleOn(String day, String time) {
    return 'You can open this door again on $day at $time.';
  }

  @override
  String get deniedScheduleNone => 'You have no schedule to open this door.';

  @override
  String get yourSchedule => 'YOUR SCHEDULE';

  @override
  String get deniedSuspendedTitle => 'Access suspended';

  @override
  String deniedSuspendedBody(String unit) {
    return 'Your access in $unit is suspended. To get it back, talk to the building\'s administration.';
  }

  @override
  String get deniedRestrictedTitle => 'Door restricted';

  @override
  String get deniedRestrictedBuildingBody =>
      'The building\'s administration restricted this door.';

  @override
  String get deniedRestrictedUnitBody =>
      'The building\'s administration restricted this door for your unit.';

  @override
  String get deniedRestrictedYouBody => 'This door is restricted for you.';

  @override
  String get deniedBluetoothBody =>
      'Your access doesn\'t allow opening over Bluetooth.';

  @override
  String get deniedRestrictedWho =>
      'Who can change it: the administration (if your unit\'s primary member restricted it, they can).';

  @override
  String get deniedGenericTitle => 'You can\'t open this door';

  @override
  String get failedTitle => 'Couldn\'t open';

  @override
  String get failedNotConnected =>
      'We couldn\'t connect to the controller. Get closer to the gate and try again.';

  @override
  String get failedNoAnswer =>
      'The controller didn\'t answer. The gate may have opened anyway: check before trying again.';

  @override
  String get failedRejected =>
      'The controller refused to open. Update your data and try again.';

  @override
  String get openInternetHint => 'Choose the door to open';

  @override
  String get byInternet => 'Over the internet';

  @override
  String get remoteGatesNone =>
      'No doors to open yet. Update your data with internet.';

  @override
  String get remoteGatesGreyHint =>
      'Doors in grey look blocked: it\'s confirmed when you open.';

  @override
  String get deniedInternetRestricted => 'Opening over the internet restricted';

  @override
  String get remoteOpeningWaiting => 'Opening…';

  @override
  String get remoteOpeningWaitingBody =>
      'Waiting for the gate to answer. It can take a few seconds.';

  @override
  String get openedByInternet => 'Opened over the internet';

  @override
  String get tryAgain => 'Try again';

  @override
  String get openOverBluetooth => 'Open over Bluetooth';

  @override
  String get remoteDeniedNotInContract =>
      'This door isn\'t part of your contract any more.';

  @override
  String get remoteDeniedDeleted => 'Your access to this building was removed.';

  @override
  String get remoteDeniedSuspended =>
      'Your access is suspended. To get it back, talk to the building\'s administration.';

  @override
  String get remoteDeniedNotYetValid => 'Your access hasn\'t started yet.';

  @override
  String get remoteDeniedExpired =>
      'Your access has expired. Talk to the building\'s administration.';

  @override
  String get remoteDeniedChannel =>
      'This door can\'t be opened over the internet.';

  @override
  String get remoteDeniedInternetBody =>
      'Your access doesn\'t allow opening over the internet.';

  @override
  String get remoteDeniedGateRestricted =>
      'This door is restricted for you right now.';

  @override
  String get remoteDeniedOutsideSchedule =>
      'You\'re outside your schedule for this door.';

  @override
  String get remoteDeniedOther =>
      'The building\'s rules don\'t allow it right now.';

  @override
  String get remoteOfflineControllerTitle => 'The gate isn\'t connected';

  @override
  String get remoteOfflineControllerBody =>
      'Its controller isn\'t online right now. If you\'re near the gate, open it over Bluetooth.';

  @override
  String get remoteFailedTimeout =>
      'The gate didn\'t answer in time. It may have opened anyway: check before trying again.';

  @override
  String get remoteFailedUnreachable =>
      'The controller couldn\'t reach the gate\'s actuator. Try again, or tell the administration.';

  @override
  String get remoteFailedRejected =>
      'The gate\'s actuator refused to open. Try again, or tell the administration.';

  @override
  String get remoteFailedUnknown =>
      'We couldn\'t confirm what happened. Check the gate before trying again.';

  @override
  String get remoteOfflineTitle => 'You need internet';

  @override
  String get remoteOfflineBody =>
      'We couldn\'t reach the server. Connect and retry, or open over Bluetooth if you\'re near the gate.';

  @override
  String get remoteErrorTitle => 'Couldn\'t send the opening';

  @override
  String get remoteErrorMembership =>
      'This access isn\'t yours any more. Update your data.';

  @override
  String get remoteErrorGate =>
      'This door no longer exists in your contract. Update your data.';

  @override
  String get remoteErrorDevice =>
      'Your account is now linked to another phone. Sign in again on this one to use it.';

  @override
  String get remoteErrorEventId =>
      'Something went wrong with this attempt. Try again.';

  @override
  String get remoteErrorTooMany =>
      'Too many attempts in a short time. Wait a minute and retry.';

  @override
  String get remoteErrorUnexpected =>
      'Something went wrong. Retry in a moment.';
}
