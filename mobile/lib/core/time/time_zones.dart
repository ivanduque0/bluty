// The full database: the CMS offers `Intl.supportedValuesOf('timeZone')`,
// which keeps old names (Europe/Amsterdam, Asia/Calcutta, UTC, US/Eastern)
// that the smaller sets drop; and it has the daylight-saving rules for years
// ahead.
import 'package:timezone/data/latest_all.dart' as tz;

/// Loads the time-zone data the app checks schedules with (in each contract's
/// zone). Called once at start; tests call it too, to use the same data.
void loadTimeZones() => tz.initializeTimeZones();
