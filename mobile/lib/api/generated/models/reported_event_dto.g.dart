// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reported_event_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReportedEventDto _$ReportedEventDtoFromJson(
  Map<String, dynamic> json,
) => _ReportedEventDto(
  direction: ReportedEventDtoDirection.fromJson(json['direction'] as String),
  result: ReportedEventDtoResult.fromJson(json['result'] as String),
  eventId: json['eventId'] as String,
  gateId: json['gateId'] as String,
  membershipId: json['membershipId'] as String,
  occurredAt: DateTime.parse(json['occurredAt'] as String),
  snapshot: EventSnapshotDto.fromJson(json['snapshot'] as Map<String, dynamic>),
  reason: json['reason'] == null
      ? null
      : ReportedEventDtoReason.fromJson(json['reason'] as String),
);

Map<String, dynamic> _$ReportedEventDtoToJson(_ReportedEventDto instance) =>
    <String, dynamic>{
      'direction': _$ReportedEventDtoDirectionEnumMap[instance.direction]!,
      'result': _$ReportedEventDtoResultEnumMap[instance.result]!,
      'eventId': instance.eventId,
      'gateId': instance.gateId,
      'membershipId': instance.membershipId,
      'occurredAt': instance.occurredAt.toIso8601String(),
      'snapshot': instance.snapshot.toJson(),
      'reason': _$ReportedEventDtoReasonEnumMap[instance.reason],
    };

const _$ReportedEventDtoDirectionEnumMap = {
  ReportedEventDtoDirection.entry: 'entry',
  ReportedEventDtoDirection.exit: 'exit',
  ReportedEventDtoDirection.$unknown: r'$unknown',
};

const _$ReportedEventDtoResultEnumMap = {
  ReportedEventDtoResult.granted: 'granted',
  ReportedEventDtoResult.denied: 'denied',
  ReportedEventDtoResult.failed: 'failed',
  ReportedEventDtoResult.$unknown: r'$unknown',
};

const _$ReportedEventDtoReasonEnumMap = {
  ReportedEventDtoReason.membershipSuspended: 'membership_suspended',
  ReportedEventDtoReason.serviceRestricted: 'service_restricted',
  ReportedEventDtoReason.gateRestricted: 'gate_restricted',
  ReportedEventDtoReason.invalidRole: 'invalid_role',
  ReportedEventDtoReason.invalidScheduleMode: 'invalid_schedule_mode',
  ReportedEventDtoReason.outsideSchedule: 'outside_schedule',
  ReportedEventDtoReason.syncExpired: 'sync_expired',
  ReportedEventDtoReason.unknownTimeZone: 'unknown_time_zone',
  ReportedEventDtoReason.notInSyncedData: 'not_in_synced_data',
  ReportedEventDtoReason.bleConnectionFailed: 'ble_connection_failed',
  ReportedEventDtoReason.controllerRejected: 'controller_rejected',
  ReportedEventDtoReason.timeout: 'timeout',
  ReportedEventDtoReason.missingKey: 'missing_key',
  ReportedEventDtoReason.invalidKey: 'invalid_key',
  ReportedEventDtoReason.actuatorUnreachable: 'actuator_unreachable',
  ReportedEventDtoReason.actuatorRejected: 'actuator_rejected',
  ReportedEventDtoReason.$unknown: r'$unknown',
};
