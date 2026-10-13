// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_membership_contract_dto.freezed.dart';
part 'app_membership_contract_dto.g.dart';

@Freezed()
abstract class AppMembershipContractDto with _$AppMembershipContractDto {
  const factory AppMembershipContractDto({
    required String id,
    required String name,
    required String timezone,
  }) = _AppMembershipContractDto;
  
  factory AppMembershipContractDto.fromJson(Map<String, Object?> json) => _$AppMembershipContractDtoFromJson(json);
}
