// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

/// Entering or leaving, as chosen in the app. Null for events recorded before it was sent.
@JsonEnum()
enum AccessEventDtoDirection {
  @JsonValue('entry')
  entry('entry'),
  @JsonValue('exit')
  exit('exit'),
  /// Default value for all unparsed values, allows backward compatibility when adding new values on the backend.
  $unknown(null);

  const AccessEventDtoDirection(this.json);

  factory AccessEventDtoDirection.fromJson(String json) => values.firstWhere(
        (e) => e.json == json,
        orElse: () => $unknown,
      );

  final String? json;

  @override
  String toString() => json?.toString() ?? super.toString();
  /// Returns all defined enum values excluding the $unknown value.
  static List<AccessEventDtoDirection> get $valuesDefined => values.where((value) => value != $unknown).toList();
}
