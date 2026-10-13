// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'service_restriction_dto_created_by_type.dart';
import 'service_restriction_dto_service.dart';

part 'service_restriction_dto.freezed.dart';
part 'service_restriction_dto.g.dart';

@Freezed()
abstract class ServiceRestrictionDto with _$ServiceRestrictionDto {
  const factory ServiceRestrictionDto({
    required ServiceRestrictionDtoService service,
    required ServiceRestrictionDtoCreatedByType createdByType,
    required String id,
    required String createdById,
    required DateTime createdAt,
  }) = _ServiceRestrictionDto;
  
  factory ServiceRestrictionDto.fromJson(Map<String, Object?> json) => _$ServiceRestrictionDtoFromJson(json);
}
