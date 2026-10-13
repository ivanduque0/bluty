// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'gate_access_dto.dart';
import 'service_access_dto.dart';

part 'effective_access_dto.freezed.dart';
part 'effective_access_dto.g.dart';

@Freezed()
abstract class EffectiveAccessDto with _$EffectiveAccessDto {
  const factory EffectiveAccessDto({
    required List<GateAccessDto> gates,
    required List<ServiceAccessDto> services,
  }) = _EffectiveAccessDto;
  
  factory EffectiveAccessDto.fromJson(Map<String, Object?> json) => _$EffectiveAccessDtoFromJson(json);
}
