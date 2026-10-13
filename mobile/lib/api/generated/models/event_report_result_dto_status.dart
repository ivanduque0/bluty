// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

/// stored or duplicate: done. rejected: will never be accepted. Remove all three from the queue.
@JsonEnum()
enum EventReportResultDtoStatus {
  @JsonValue('stored')
  stored('stored'),
  @JsonValue('duplicate')
  duplicate('duplicate'),
  @JsonValue('rejected')
  rejected('rejected'),
  /// Default value for all unparsed values, allows backward compatibility when adding new values on the backend.
  $unknown(null);

  const EventReportResultDtoStatus(this.json);

  factory EventReportResultDtoStatus.fromJson(String json) => values.firstWhere(
        (e) => e.json == json,
        orElse: () => $unknown,
      );

  final String? json;

  @override
  String toString() => json?.toString() ?? super.toString();
  /// Returns all defined enum values excluding the $unknown value.
  static List<EventReportResultDtoStatus> get $valuesDefined => values.where((value) => value != $unknown).toList();
}
