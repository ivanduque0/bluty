// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

/// Required for `denied` (membership_suspended, service_restricted, gate_restricted,.
/// invalid_role, invalid_schedule_mode, outside_schedule, sync_expired,.
/// unknown_time_zone, not_in_synced_data) and `failed` (ble_connection_failed,.
/// controller_rejected, timeout, missing_key, invalid_key, actuator_unreachable,.
/// actuator_rejected). Null for `granted`.
@JsonEnum()
enum ReportedEventDtoReason {
  @JsonValue('membership_suspended')
  membershipSuspended('membership_suspended'),
  @JsonValue('service_restricted')
  serviceRestricted('service_restricted'),
  @JsonValue('gate_restricted')
  gateRestricted('gate_restricted'),
  @JsonValue('invalid_role')
  invalidRole('invalid_role'),
  @JsonValue('invalid_schedule_mode')
  invalidScheduleMode('invalid_schedule_mode'),
  @JsonValue('outside_schedule')
  outsideSchedule('outside_schedule'),
  @JsonValue('sync_expired')
  syncExpired('sync_expired'),
  @JsonValue('unknown_time_zone')
  unknownTimeZone('unknown_time_zone'),
  @JsonValue('not_in_synced_data')
  notInSyncedData('not_in_synced_data'),
  @JsonValue('ble_connection_failed')
  bleConnectionFailed('ble_connection_failed'),
  @JsonValue('controller_rejected')
  controllerRejected('controller_rejected'),
  @JsonValue('timeout')
  timeout('timeout'),
  @JsonValue('missing_key')
  missingKey('missing_key'),
  @JsonValue('invalid_key')
  invalidKey('invalid_key'),
  @JsonValue('actuator_unreachable')
  actuatorUnreachable('actuator_unreachable'),
  @JsonValue('actuator_rejected')
  actuatorRejected('actuator_rejected'),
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
