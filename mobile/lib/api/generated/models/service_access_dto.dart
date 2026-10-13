// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'service_access_dto_restricted_at.dart';
import 'service_access_dto_service.dart';

part 'service_access_dto.freezed.dart';
part 'service_access_dto.g.dart';

@Freezed()
abstract class ServiceAccessDto with _$ServiceAccessDto {
  const factory ServiceAccessDto({
    required ServiceAccessDtoService service,
    required ServiceAccessDtoRestrictedAt? restrictedAt,
    required bool allowed,
  }) = _ServiceAccessDto;
  
  factory ServiceAccessDto.fromJson(Map<String, Object?> json) => _$ServiceAccessDtoFromJson(json);
}
