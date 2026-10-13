// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_events_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReportEventsDto _$ReportEventsDtoFromJson(Map<String, dynamic> json) =>
    _ReportEventsDto(
      events: (json['events'] as List<dynamic>)
          .map((e) => ReportedEventDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ReportEventsDtoToJson(_ReportEventsDto instance) =>
    <String, dynamic>{
      'events': instance.events.map((e) => e.toJson()).toList(),
    };
