// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_window_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ScheduleWindowDto _$ScheduleWindowDtoFromJson(Map<String, dynamic> json) =>
    _ScheduleWindowDto(
      dayOfWeek: ScheduleWindowDtoDayOfWeek.fromJson(
        json['dayOfWeek'] as String,
      ),
      start: json['start'] as String,
      end: json['end'] as String,
    );

Map<String, dynamic> _$ScheduleWindowDtoToJson(_ScheduleWindowDto instance) =>
    <String, dynamic>{
      'dayOfWeek': _$ScheduleWindowDtoDayOfWeekEnumMap[instance.dayOfWeek]!,
      'start': instance.start,
      'end': instance.end,
    };

const _$ScheduleWindowDtoDayOfWeekEnumMap = {
  ScheduleWindowDtoDayOfWeek.monday: 'monday',
  ScheduleWindowDtoDayOfWeek.tuesday: 'tuesday',
  ScheduleWindowDtoDayOfWeek.wednesday: 'wednesday',
  ScheduleWindowDtoDayOfWeek.thursday: 'thursday',
  ScheduleWindowDtoDayOfWeek.friday: 'friday',
  ScheduleWindowDtoDayOfWeek.saturday: 'saturday',
  ScheduleWindowDtoDayOfWeek.sunday: 'sunday',
  ScheduleWindowDtoDayOfWeek.$unknown: r'$unknown',
};
