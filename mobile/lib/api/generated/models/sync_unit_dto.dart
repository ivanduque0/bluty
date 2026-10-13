// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'sync_unit_dto.freezed.dart';
part 'sync_unit_dto.g.dart';

@Freezed()
abstract class SyncUnitDto with _$SyncUnitDto {
  const factory SyncUnitDto({
    required String id,
    required String label,
  }) = _SyncUnitDto;
  
  factory SyncUnitDto.fromJson(Map<String, Object?> json) => _$SyncUnitDtoFromJson(json);
}
