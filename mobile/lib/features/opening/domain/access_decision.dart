import 'package:bluty/features/opening/domain/opening_membership.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'access_decision.freezed.dart';

/// Why the app won't open, in the order it checks (the first that fails).
enum DenialReason {
  /// Not synced within the validity window (ADR-0004: 7 days).
  syncExpired,

  /// The gate isn't one of this membership's contract.
  gateNotInContract,
  membershipSuspended,

  /// Opening over Bluetooth restricted (or not known: fails closed).
  serviceRestricted,
  gateRestricted,

  /// A role or schedule mode this version doesn't know (fails closed).
  invalidRole,
  invalidScheduleMode,

  /// The contract's time zone isn't in the app's time-zone data.
  unknownTimeZone,
  outsideSchedule,
}

/// When the next window starts, in the contract's local time: [daysAhead]
/// from today (0 = later today) at [minute] since midnight.
@freezed
abstract class NextOpening with _$NextOpening {
  const factory NextOpening({required int daysAhead, required int minute}) =
      _NextOpening;
}

@freezed
sealed class AccessDecision with _$AccessDecision {
  const factory AccessDecision.granted() = AccessGranted;

  const factory AccessDecision.denied(
    DenialReason reason, {

    /// Where the restriction was set, for `serviceRestricted` and
    /// `gateRestricted`.
    RestrictionLevel? level,

    /// For `outsideSchedule`; null without any window.
    NextOpening? nextOpening,
  }) = AccessDenied;
}
