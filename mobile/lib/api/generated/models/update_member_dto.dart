// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'schedule_window_dto.dart';
import 'update_member_dto_role.dart';

part 'update_member_dto.freezed.dart';
part 'update_member_dto.g.dart';

@Freezed()
abstract class UpdateMemberDto with _$UpdateMemberDto {
  const factory UpdateMemberDto({
    UpdateMemberDtoRole? role,

    /// Omit to keep the current schedule; null or [] for access at any time.
    /// Changing to primary always removes the schedule.
    List<ScheduleWindowDto>? schedule,
  }) = _UpdateMemberDto;
  
  factory UpdateMemberDto.fromJson(Map<String, Object?> json) => _$UpdateMemberDtoFromJson(json);
}
