import 'package:bluty/features/opening/domain/access_decision.dart';
import 'package:bluty/features/opening/domain/open_channel.dart';
import 'package:bluty/features/opening/domain/opening_membership.dart';
import 'package:bluty/l10n/app_localizations.dart';

/// Why the person can't open this gate through [channel], as they'd say it.
String deniedText(
  AppLocalizations l10n,
  AccessDenied denied, {
  OpenChannel channel = OpenChannel.bluetooth,
}) => switch (denied.reason) {
  DenialReason.syncExpired => l10n.deniedSyncExpired,
  DenialReason.gateNotInContract => l10n.deniedNoAccess,
  DenialReason.membershipSuspended => l10n.deniedSuspended,
  DenialReason.serviceRestricted => switch (channel) {
    OpenChannel.bluetooth => l10n.deniedBluetoothRestricted,
    OpenChannel.internet => l10n.deniedInternetRestricted,
  },
  DenialReason.gateRestricted => switch (denied.level) {
    RestrictionLevel.contract => l10n.deniedRestrictedByBuilding,
    RestrictionLevel.unit => l10n.deniedRestrictedForUnit,
    RestrictionLevel.membership => l10n.deniedRestrictedForYou,
    RestrictionLevel.unknown || null => l10n.deniedRestricted,
  },
  // Values from a newer API, or a time zone this version doesn't have.
  DenialReason.invalidRole ||
  DenialReason.invalidScheduleMode ||
  DenialReason.unknownTimeZone => l10n.deniedUpdateApp,
  DenialReason.outsideSchedule => l10n.deniedOutsideSchedule,
};
