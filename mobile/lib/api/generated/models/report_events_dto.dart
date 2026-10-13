// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'reported_event_dto.dart';

part 'report_events_dto.freezed.dart';
part 'report_events_dto.g.dart';

@Freezed()
abstract class ReportEventsDto with _$ReportEventsDto {
  const factory ReportEventsDto({
    required List<ReportedEventDto> events,
  }) = _ReportEventsDto;
  
  factory ReportEventsDto.fromJson(Map<String, Object?> json) => _$ReportEventsDtoFromJson(json);
}
