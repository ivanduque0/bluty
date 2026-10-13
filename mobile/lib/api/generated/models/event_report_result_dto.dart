// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'event_report_result_dto_reason.dart';
import 'event_report_result_dto_status.dart';

part 'event_report_result_dto.freezed.dart';
part 'event_report_result_dto.g.dart';

@Freezed()
abstract class EventReportResultDto with _$EventReportResultDto {
  const factory EventReportResultDto({
    /// stored or duplicate: done. rejected: will never be accepted. Remove all three from the queue.
    required EventReportResultDtoStatus status,
    required String eventId,
    EventReportResultDtoReason? reason,
  }) = _EventReportResultDto;
  
  factory EventReportResultDto.fromJson(Map<String, Object?> json) => _$EventReportResultDtoFromJson(json);
}
