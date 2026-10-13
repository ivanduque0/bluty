// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'event_report_result_dto.dart';

part 'report_events_response_dto.freezed.dart';
part 'report_events_response_dto.g.dart';

@Freezed()
abstract class ReportEventsResponseDto with _$ReportEventsResponseDto {
  const factory ReportEventsResponseDto({
    /// One per event, in the order they were sent.
    required List<EventReportResultDto> results,
  }) = _ReportEventsResponseDto;
  
  factory ReportEventsResponseDto.fromJson(Map<String, Object?> json) => _$ReportEventsResponseDtoFromJson(json);
}
