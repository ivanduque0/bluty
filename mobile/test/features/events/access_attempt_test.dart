import 'package:bluty/features/events/domain/access_attempt.dart';
import 'package:bluty/features/opening/domain/access_decision.dart';
import 'package:bluty/features/opening/domain/open_gate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('each denial has its own reason', () {
    expect(
      {for (final d in DenialReason.values) d: AttemptReason.ofDenial(d)},
      {
        DenialReason.syncExpired: AttemptReason.syncExpired,
        DenialReason.gateNotInContract: AttemptReason.notInSyncedData,
        DenialReason.membershipSuspended: AttemptReason.membershipSuspended,
        DenialReason.serviceRestricted: AttemptReason.serviceRestricted,
        DenialReason.gateRestricted: AttemptReason.gateRestricted,
        DenialReason.invalidRole: AttemptReason.invalidRole,
        DenialReason.invalidScheduleMode: AttemptReason.invalidScheduleMode,
        DenialReason.unknownTimeZone: AttemptReason.unknownTimeZone,
        DenialReason.outsideSchedule: AttemptReason.outsideSchedule,
      },
    );
  });

  test('each failure of the exchange has its own reason', () {
    expect(
      {for (final f in OpeningFailure.values) f: AttemptReason.ofFailure(f)},
      {
        OpeningFailure.notConnected: AttemptReason.bluetoothFailed,
        OpeningFailure.noAnswer: AttemptReason.timeout,
        OpeningFailure.rejected: AttemptReason.controllerRejected,
        OpeningFailure.actuatorUnreachable: AttemptReason.actuatorUnreachable,
        OpeningFailure.actuatorRejected: AttemptReason.actuatorRejected,
      },
    );
  });
}
