// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_report_result_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EventReportResultDto _$EventReportResultDtoFromJson(
  Map<String, dynamic> json,
) => _EventReportResultDto(
  status: EventReportResultDtoStatus.fromJson(json['status'] as String),
  eventId: json['eventId'] as String,
  reason: json['reason'] == null
      ? null
      : EventReportResultDtoReason.fromJson(json['reason'] as String),
);

Map<String, dynamic> _$EventReportResultDtoToJson(
  _EventReportResultDto instance,
) => <String, dynamic>{
  'status': _$EventReportResultDtoStatusEnumMap[instance.status]!,
  'eventId': instance.eventId,
  'reason': _$EventReportResultDtoReasonEnumMap[instance.reason],
};

const _$EventReportResultDtoStatusEnumMap = {
  EventReportResultDtoStatus.stored: 'stored',
  EventReportResultDtoStatus.duplicate: 'duplicate',
  EventReportResultDtoStatus.rejected: 'rejected',
  EventReportResultDtoStatus.$unknown: r'$unknown',
};

const _$EventReportResultDtoReasonEnumMap = {
  EventReportResultDtoReason.membershipNotFound: 'membership_not_found',
  EventReportResultDtoReason.gateNotInContract: 'gate_not_in_contract',
  EventReportResultDtoReason.invalidReason: 'invalid_reason',
  EventReportResultDtoReason.occurredInFuture: 'occurred_in_future',
  EventReportResultDtoReason.tooOld: 'too_old',
  EventReportResultDtoReason.eventIdConflict: 'event_id_conflict',
  EventReportResultDtoReason.$unknown: r'$unknown',
};
