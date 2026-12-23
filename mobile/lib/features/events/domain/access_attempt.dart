import 'package:bluty/features/opening/domain/access_decision.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/open_gate.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'access_attempt.freezed.dart';

enum AttemptResult { granted, denied, failed }

/// Why an attempt was denied (the app's checks) or failed.
enum AttemptReason {
  syncExpired,
  membershipSuspended,
  serviceRestricted,
  gateRestricted,
  invalidRole,
  invalidScheduleMode,
  unknownTimeZone,
  outsideSchedule,

  /// The gate or the membership isn't in the phone's data.
  notInSyncedData,
  bluetoothFailed,
  timeout,
  controllerRejected,

  /// The controller accepted, but the gate's actuator didn't open.
  actuatorUnreachable,
  actuatorRejected,

  /// No key for the controller on the phone: nothing was sent.
  missingKey,

  /// A key that doesn't decode to 32 bytes: nothing was sent.
  invalidKey;

  factory AttemptReason.ofDenial(DenialReason reason) => switch (reason) {
    DenialReason.syncExpired => syncExpired,
    DenialReason.gateNotInContract => notInSyncedData,
    DenialReason.membershipSuspended => membershipSuspended,
    DenialReason.serviceRestricted => serviceRestricted,
    DenialReason.gateRestricted => gateRestricted,
    DenialReason.invalidRole => invalidRole,
    DenialReason.invalidScheduleMode => invalidScheduleMode,
    DenialReason.unknownTimeZone => unknownTimeZone,
    DenialReason.outsideSchedule => outsideSchedule,
  };

  factory AttemptReason.ofFailure(OpeningFailure failure) => switch (failure) {
    OpeningFailure.notConnected => bluetoothFailed,
    OpeningFailure.noAnswer => timeout,
    OpeningFailure.rejected => controllerRejected,
    OpeningFailure.actuatorUnreachable => actuatorUnreachable,
    OpeningFailure.actuatorRejected => actuatorRejected,
  };
}

/// One attempt to open a gate, as the access log keeps it (S6): who is added
/// when it's recorded.
@freezed
abstract class AccessAttempt with _$AccessAttempt {
  @Assert(
    '(result == AttemptResult.granted) == (reason == null)',
    'a reason, unless granted',
  )
  const factory AccessAttempt({
    /// The command's `eventId` when one was sent, so the controller's own
    /// report of it is the same event.
    required String eventId,
    required String gateId,
    required String membershipId,
    required OpenDirection direction,
    required AttemptResult result,
    required AttemptReason? reason,
    required DateTime occurredAt,

    // As the person saw them.
    required String gateName,
    required String unitLabel,
    required String contractName,
  }) = _AccessAttempt;
}
