// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'gate_restriction_dto.dart';
import 'service_restriction_dto.dart';

part 'restrictions_at_level_dto.freezed.dart';
part 'restrictions_at_level_dto.g.dart';

@Freezed()
abstract class RestrictionsAtLevelDto with _$RestrictionsAtLevelDto {
  const factory RestrictionsAtLevelDto({
    required List<GateRestrictionDto> gates,
    required List<ServiceRestrictionDto> services,
  }) = _RestrictionsAtLevelDto;
  
  factory RestrictionsAtLevelDto.fromJson(Map<String, Object?> json) => _$RestrictionsAtLevelDtoFromJson(json);
}
