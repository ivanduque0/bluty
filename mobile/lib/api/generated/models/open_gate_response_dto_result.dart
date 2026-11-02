// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

/// granted: the controller opened the gate. denied: the access rules refused it. failed: it didn't open.
@JsonEnum()
enum OpenGateResponseDtoResult {
  @JsonValue('granted')
  granted('granted'),
  @JsonValue('denied')
  denied('denied'),
  @JsonValue('failed')
  failed('failed'),
  /// Default value for all unparsed values, allows backward compatibility when adding new values on the backend.
  $unknown(null);

  const OpenGateResponseDtoResult(this.json);

  factory OpenGateResponseDtoResult.fromJson(String json) => values.firstWhere(
        (e) => e.json == json,
        orElse: () => $unknown,
      );

  final String? json;

  @override
  String toString() => json?.toString() ?? super.toString();
  /// Returns all defined enum values excluding the $unknown value.
  static List<OpenGateResponseDtoResult> get $valuesDefined => values.where((value) => value != $unknown).toList();
}
