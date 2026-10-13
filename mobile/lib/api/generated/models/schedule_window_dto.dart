// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'schedule_window_dto_day_of_week.dart';

part 'schedule_window_dto.freezed.dart';
part 'schedule_window_dto.g.dart';

@Freezed()
abstract class ScheduleWindowDto with _$ScheduleWindowDto {
  const factory ScheduleWindowDto({
    required ScheduleWindowDtoDayOfWeek dayOfWeek,
    required String start,

    /// "24:00" means end of day. An end earlier than the start crosses midnight.
    /// (e.g. 22:00–06:00) and is stored as two rules.
    required String end,
  }) = _ScheduleWindowDto;
  
  factory ScheduleWindowDto.fromJson(Map<String, Object?> json) => _$ScheduleWindowDtoFromJson(json);
}
