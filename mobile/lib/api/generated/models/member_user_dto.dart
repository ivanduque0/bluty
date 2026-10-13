// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'member_user_dto.freezed.dart';
part 'member_user_dto.g.dart';

@Freezed()
abstract class MemberUserDto with _$MemberUserDto {
  const factory MemberUserDto({
    required String id,
    required String fullName,
    required String phone,
    required String? email,
  }) = _MemberUserDto;
  
  factory MemberUserDto.fromJson(Map<String, Object?> json) => _$MemberUserDtoFromJson(json);
}
