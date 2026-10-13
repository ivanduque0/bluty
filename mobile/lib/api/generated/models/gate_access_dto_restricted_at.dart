// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

/// Widest level that restricts it; null when allowed.
@JsonEnum()
enum GateAccessDtoRestrictedAt {
  @JsonValue('contract')
  contract('contract'),
  @JsonValue('unit')
  unit('unit'),
  @JsonValue('membership')
  membership('membership'),
  /// Default value for all unparsed values, allows backward compatibility when adding new values on the backend.
  $unknown(null);

  const GateAccessDtoRestrictedAt(this.json);

  factory GateAccessDtoRestrictedAt.fromJson(String json) => values.firstWhere(
        (e) => e.json == json,
        orElse: () => $unknown,
      );

  final String? json;

  @override
  String toString() => json?.toString() ?? super.toString();
  /// Returns all defined enum values excluding the $unknown value.
  static List<GateAccessDtoRestrictedAt> get $valuesDefined => values.where((value) => value != $unknown).toList();
}
