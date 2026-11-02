import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/opening/domain/access_decision.dart';
import 'package:bluty/features/opening/domain/opening_membership.dart';
import 'package:bluty/features/sync/domain/sync_validity.dart';
import 'package:timezone/timezone.dart' as tz;

/// Decides offline whether [membership] may open [gateId] over Bluetooth at
/// [now], as the backend does (`backend/src/access/domain/access-policy.ts`,
/// ADR-0004 and ADR-0005), plus the app's own check: data synced within its
/// validity. The first check that fails is the reason. Fails closed on
/// anything it doesn't know.
///
/// The time-zone data must be loaded first (`initializeTimeZones`).
/// `validFrom` / `validUntil` aren't synced, so they aren't checked here.
AccessDecision evaluateBluetoothAccess({
  required OpeningMembership membership,
  required String gateId,
  required SyncValidity validity,
  required DateTime now,
}) {
  if (!validity.isValidAt(now)) {
    return const AccessDenied(DenialReason.syncExpired);
  }
  return _evaluate(
    membership: membership,
    gateId: gateId,
    service: OpeningService.bluetooth,
    now: now,
  );
}

/// What the synced data says about opening [gateId] over the internet at
/// [now]: the same rules as [evaluateBluetoothAccess] with the internet
/// service, without the data's validity (the backend decides with current
/// data). Only to grey a gate out with the reason: it never blocks opening.
AccessDecision evaluateInternetAccess({
  required OpeningMembership membership,
  required String gateId,
  required DateTime now,
}) => _evaluate(
  membership: membership,
  gateId: gateId,
  service: OpeningService.internet,
  now: now,
);

AccessDecision _evaluate({
  required OpeningMembership membership,
  required String gateId,
  required OpeningService service,
  required DateTime now,
}) {
  final gate = membership.gates[gateId];
  if (gate == null) return const AccessDenied(DenialReason.gateNotInContract);
  if (membership.suspended) {
    return const AccessDenied(DenialReason.membershipSuspended);
  }

  final access = membership.services[service];
  if (access == null) {
    return const AccessDenied(DenialReason.serviceRestricted);
  }
  if (!access.allowed) {
    return AccessDenied(
      DenialReason.serviceRestricted,
      level: access.restrictedAt,
    );
  }
  if (!gate.allowed) {
    return AccessDenied(DenialReason.gateRestricted, level: gate.restrictedAt);
  }

  return switch (membership.role) {
    MemberRole.primary => const AccessGranted(),
    MemberRole.secondary || MemberRole.employee => _schedule(membership, now),
    MemberRole.unknown => const AccessDenied(DenialReason.invalidRole),
  };
}

AccessDecision _schedule(OpeningMembership membership, DateTime now) {
  switch (membership.scheduleMode) {
    case ScheduleMode.always:
      return const AccessGranted();
    case ScheduleMode.unknown:
      return const AccessDenied(DenialReason.invalidScheduleMode);
    case ScheduleMode.scheduled:
      final location = contractLocation(membership.timeZone);
      if (location == null) {
        return const AccessDenied(DenialReason.unknownTimeZone);
      }
      final local = tz.TZDateTime.from(now, location);
      final minute = local.hour * 60 + local.minute;
      final inside = membership.schedule.any(
        (rule) =>
            rule.day == local.weekday &&
            rule.startMinute <= minute &&
            minute < rule.endMinute,
      );
      return inside
          ? const AccessGranted()
          : AccessDenied(
              DenialReason.outsideSchedule,
              nextOpening: _nextOpening(
                membership.schedule,
                local.weekday,
                minute,
              ),
            );
  }
}

/// The zone by its IANA name, in any capitals (the backend stores the name as
/// typed, and `Intl` accepts "america/bogota"); null if unknown.
tz.Location? contractLocation(String name) {
  try {
    return tz.getLocation(name);
  } on tz.LocationNotFoundException {
    final lower = name.toLowerCase();
    for (final MapEntry(:key, :value)
        in tz.timeZoneDatabase.locations.entries) {
      if (key.toLowerCase() == lower) return value;
    }
    return null;
  }
}

/// The first window that starts after [minute] of [weekday], within a week
/// (the same window a week later included); null without windows.
NextOpening? _nextOpening(List<ScheduleRule> rules, int weekday, int minute) {
  NextOpening? next;
  for (final rule in rules) {
    var daysAhead = (rule.day - weekday) % 7;
    if (daysAhead == 0 && rule.startMinute <= minute) daysAhead = 7;
    final candidate = NextOpening(
      daysAhead: daysAhead,
      minute: rule.startMinute,
    );
    final sooner =
        next == null ||
        candidate.daysAhead < next.daysAhead ||
        (candidate.daysAhead == next.daysAhead &&
            candidate.minute < next.minute);
    if (sooner) next = candidate;
  }
  return next;
}
