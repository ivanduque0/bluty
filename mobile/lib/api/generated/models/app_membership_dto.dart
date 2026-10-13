// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'app_membership_contract_dto.dart';
import 'app_membership_dto_role.dart';
import 'app_membership_unit_dto.dart';

part 'app_membership_dto.freezed.dart';
part 'app_membership_dto.g.dart';

@Freezed()
abstract class AppMembershipDto with _$AppMembershipDto {
  const factory AppMembershipDto({
    required String id,
    required AppMembershipDtoRole role,

    /// The member can use the app; opening shows that their access is suspended.
    required bool suspended,
    required AppMembershipUnitDto unit,
    required AppMembershipContractDto contract,
  }) = _AppMembershipDto;
  
  factory AppMembershipDto.fromJson(Map<String, Object?> json) => _$AppMembershipDtoFromJson(json);
}
