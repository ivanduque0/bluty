// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_events_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReportEventsResponseDto _$ReportEventsResponseDtoFromJson(
  Map<String, dynamic> json,
) => _ReportEventsResponseDto(
  results: (json['results'] as List<dynamic>)
      .map((e) => EventReportResultDto.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ReportEventsResponseDtoToJson(
  _ReportEventsResponseDto instance,
) => <String, dynamic>{
  'results': instance.results.map((e) => e.toJson()).toList(),
};
