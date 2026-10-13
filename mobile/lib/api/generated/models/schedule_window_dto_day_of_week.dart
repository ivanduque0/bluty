// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

@JsonEnum()
enum ScheduleWindowDtoDayOfWeek {
  @JsonValue('monday')
  monday('monday'),
  @JsonValue('tuesday')
  tuesday('tuesday'),
  @JsonValue('wednesday')
  wednesday('wednesday'),
  @JsonValue('thursday')
  thursday('thursday'),
  @JsonValue('friday')
  friday('friday'),
  @JsonValue('saturday')
  saturday('saturday'),
  @JsonValue('sunday')
  sunday('sunday'),
  /// Default value for all unparsed values, allows backward compatibility when adding new values on the backend.
  $unknown(null);

  const ScheduleWindowDtoDayOfWeek(this.json);

  factory ScheduleWindowDtoDayOfWeek.fromJson(String json) => values.firstWhere(
        (e) => e.json == json,
        orElse: () => $unknown,
      );

  final String? json;

  @override
  String toString() => json?.toString() ?? super.toString();
  /// Returns all defined enum values excluding the $unknown value.
  static List<ScheduleWindowDtoDayOfWeek> get $valuesDefined => values.where((value) => value != $unknown).toList();
}
