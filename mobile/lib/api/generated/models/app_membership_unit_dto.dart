// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_membership_unit_dto.freezed.dart';
part 'app_membership_unit_dto.g.dart';

@Freezed()
abstract class AppMembershipUnitDto with _$AppMembershipUnitDto {
  const factory AppMembershipUnitDto({
    required String id,
    required String label,
  }) = _AppMembershipUnitDto;
  
  factory AppMembershipUnitDto.fromJson(Map<String, Object?> json) => _$AppMembershipUnitDtoFromJson(json);
}
