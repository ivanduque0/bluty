// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'member_response_dto_role.dart';
import 'member_response_dto_schedule_mode.dart';
import 'member_response_dto_suspended_by.dart';
import 'member_user_dto.dart';
import 'schedule_window_dto.dart';

part 'member_response_dto.freezed.dart';
part 'member_response_dto.g.dart';

@Freezed()
abstract class MemberResponseDto with _$MemberResponseDto {
  const factory MemberResponseDto({
    required MemberResponseDtoRole role,
    required MemberResponseDtoScheduleMode scheduleMode,

    /// Empty when scheduleMode is "always".
    required List<ScheduleWindowDto> schedule,

    /// Who suspended the member. Primary members can't reactivate a suspension by the administration.
    required MemberResponseDtoSuspendedBy? suspendedBy,

    /// Membership id.
    required String id,
    required String unitId,
    required bool suspended,
    required DateTime? suspendedAt,
    required DateTime createdAt,
    required MemberUserDto user,
  }) = _MemberResponseDto;
  
  factory MemberResponseDto.fromJson(Map<String, Object?> json) => _$MemberResponseDtoFromJson(json);
}
