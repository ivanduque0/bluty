// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'gate_access_dto_restricted_at.dart';
import 'gate_access_dto_type.dart';

part 'gate_access_dto.freezed.dart';
part 'gate_access_dto.g.dart';

@Freezed()
abstract class GateAccessDto with _$GateAccessDto {
  const factory GateAccessDto({
    /// Who it is for.
    required GateAccessDtoType type,

    /// Widest level that restricts it; null when allowed.
    required GateAccessDtoRestrictedAt? restrictedAt,
    required String gateId,
    required String name,
    required bool allowed,
  }) = _GateAccessDto;
  
  factory GateAccessDto.fromJson(Map<String, Object?> json) => _$GateAccessDtoFromJson(json);
}
