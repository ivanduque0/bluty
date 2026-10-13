// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'gate_restriction_dto_created_by_type.dart';

part 'gate_restriction_dto.freezed.dart';
part 'gate_restriction_dto.g.dart';

@Freezed()
abstract class GateRestrictionDto with _$GateRestrictionDto {
  const factory GateRestrictionDto({
    /// Who created it. Restrictions set from the CMS can't be lifted by members.
    required GateRestrictionDtoCreatedByType createdByType,
    required String id,
    required String gateId,
    required String gateName,
    required String createdById,
    required DateTime createdAt,
  }) = _GateRestrictionDto;
  
  factory GateRestrictionDto.fromJson(Map<String, Object?> json) => _$GateRestrictionDtoFromJson(json);
}
