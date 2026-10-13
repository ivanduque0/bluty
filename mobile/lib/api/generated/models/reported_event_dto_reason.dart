// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

/// Required for `denied` (membership_suspended, service_restricted, gate_restricted,.
/// outside_schedule, sync_expired) and `failed` (ble_connection_failed,.
/// controller_rejected, timeout). Null for `granted`.
@JsonEnum()
enum ReportedEventDtoReason {
  @JsonValue('membership_suspended')
  membershipSuspended('membership_suspended'),
  @JsonValue('service_restricted')
  serviceRestricted('service_restricted'),
  @JsonValue('gate_restricted')
  gateRestricted('gate_restricted'),
  @JsonValue('outside_schedule')
  outsideSchedule('outside_schedule'),
  @JsonValue('sync_expired')
  syncExpired('sync_expired'),
  @JsonValue('ble_connection_failed')
  bleConnectionFailed('ble_connection_failed'),
  @JsonValue('controller_rejected')
  controllerRejected('controller_rejected'),
  @JsonValue('timeout')
  timeout('timeout'),
  /// Default value for all unparsed values, allows backward compatibility when adding new values on the backend.
  $unknown(null);

  const ReportedEventDtoReason(this.json);

  factory ReportedEventDtoReason.fromJson(String json) => values.firstWhere(
        (e) => e.json == json,
        orElse: () => $unknown,
      );

  final String? json;

  @override
  String toString() => json?.toString() ?? super.toString();
  /// Returns all defined enum values excluding the $unknown value.
  static List<ReportedEventDtoReason> get $valuesDefined => values.where((value) => value != $unknown).toList();
}
