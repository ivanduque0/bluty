import 'package:bluty/features/remote_opening/domain/remote_opening.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group("denial reasons, from the backend's DenyReason", () {
    const codes = {
      'gate_not_in_contract': RemoteDenialReason.gateNotInContract,
      'membership_deleted': RemoteDenialReason.membershipDeleted,
      'membership_suspended': RemoteDenialReason.membershipSuspended,
      'membership_not_yet_valid': RemoteDenialReason.membershipNotYetValid,
      'membership_expired': RemoteDenialReason.membershipExpired,
      'invalid_channel': RemoteDenialReason.invalidChannel,
      'service_restricted': RemoteDenialReason.serviceRestricted,
      'gate_restricted': RemoteDenialReason.gateRestricted,
      'invalid_role': RemoteDenialReason.invalidRole,
      'invalid_schedule_mode': RemoteDenialReason.invalidScheduleMode,
      'outside_schedule': RemoteDenialReason.outsideSchedule,
    };

    for (final MapEntry(key: code, value: reason) in codes.entries) {
      test(code, () => expect(RemoteDenialReason.fromCode(code), reason));
    }

    test("one this version doesn't know, or none: unknown", () {
      expect(
        RemoteDenialReason.fromCode('moon_phase'),
        RemoteDenialReason.unknown,
      );
      expect(RemoteDenialReason.fromCode(null), RemoteDenialReason.unknown);
    });
  });

  group('failure reasons, from the backend and the controller', () {
    const codes = {
      'controller_offline': RemoteFailureReason.controllerOffline,
      'controller_timeout': RemoteFailureReason.controllerTimeout,
      'actuator_unreachable': RemoteFailureReason.actuatorUnreachable,
      'actuator_rejected': RemoteFailureReason.actuatorRejected,
    };

    for (final MapEntry(key: code, value: reason) in codes.entries) {
      test(code, () => expect(RemoteFailureReason.fromCode(code), reason));
    }

    test("one this version doesn't know, or none: unknown", () {
      expect(
        RemoteFailureReason.fromCode('relay_melted'),
        RemoteFailureReason.unknown,
      );
      expect(RemoteFailureReason.fromCode(null), RemoteFailureReason.unknown);
    });
  });
}
