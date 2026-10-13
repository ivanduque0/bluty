// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

@JsonEnum()
enum EventReportResultDtoReason {
  @JsonValue('membership_not_found')
  membershipNotFound('membership_not_found'),
  @JsonValue('gate_not_in_contract')
  gateNotInContract('gate_not_in_contract'),
  @JsonValue('invalid_reason')
  invalidReason('invalid_reason'),
  @JsonValue('occurred_in_future')
  occurredInFuture('occurred_in_future'),
  @JsonValue('too_old')
  tooOld('too_old'),
  @JsonValue('event_id_conflict')
  eventIdConflict('event_id_conflict'),
  /// Default value for all unparsed values, allows backward compatibility when adding new values on the backend.
  $unknown(null);

  const EventReportResultDtoReason(this.json);

  factory EventReportResultDtoReason.fromJson(String json) => values.firstWhere(
        (e) => e.json == json,
        orElse: () => $unknown,
      );

  final String? json;

  @override
  String toString() => json?.toString() ?? super.toString();
  /// Returns all defined enum values excluding the $unknown value.
  static List<EventReportResultDtoReason> get $valuesDefined => values.where((value) => value != $unknown).toList();
}
