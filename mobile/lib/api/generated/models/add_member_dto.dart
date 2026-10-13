// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'add_member_dto_role.dart';
import 'schedule_window_dto.dart';

part 'add_member_dto.freezed.dart';
part 'add_member_dto.g.dart';

@Freezed()
abstract class AddMemberDto with _$AddMemberDto {
  const factory AddMemberDto({
    required AddMemberDtoRole role,

    /// App login. Numbers without a country code are read as Venezuelan. If an app user.
    /// already has this phone, that account is reused as is.
    required String phone,

    /// Required when no app user has the phone yet (see the phone lookup). Ignored for an.
    /// existing user, who keeps their name.
    String? fullName,
    String? email,

    /// Omit for access at any time (the default). Not allowed for primary members.
    List<ScheduleWindowDto>? schedule,
  }) = _AddMemberDto;
  
  factory AddMemberDto.fromJson(Map<String, Object?> json) => _$AddMemberDtoFromJson(json);
}
