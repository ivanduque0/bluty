// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'access_event_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AccessEventDto _$AccessEventDtoFromJson(Map<String, dynamic> json) =>
    _AccessEventDto(
      channel: AccessEventDtoChannel.fromJson(json['channel'] as String),
      direction: json['direction'] == null
          ? null
          : AccessEventDtoDirection.fromJson(json['direction'] as String),
      result: AccessEventDtoResult.fromJson(json['result'] as String),
      id: json['id'] as String,
      gateId: json['gateId'] as String,
      membershipId: json['membershipId'] as String,
      reason: json['reason'] as String?,
      occurredAt: DateTime.parse(json['occurredAt'] as String),
      receivedAt: DateTime.parse(json['receivedAt'] as String),
      reportedByApp: json['reportedByApp'] as bool,
      reportedByDevice: json['reportedByDevice'] as bool,
      snapshotFromApp: json['snapshotFromApp'] as bool,
      snapshot: EventSnapshotDto.fromJson(
        json['snapshot'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$AccessEventDtoToJson(_AccessEventDto instance) =>
    <String, dynamic>{
      'channel': _$AccessEventDtoChannelEnumMap[instance.channel]!,
      'direction': _$AccessEventDtoDirectionEnumMap[instance.direction],
      'result': _$AccessEventDtoResultEnumMap[instance.result]!,
      'id': instance.id,
      'gateId': instance.gateId,
      'membershipId': instance.membershipId,
      'reason': instance.reason,
      'occurredAt': instance.occurredAt.toIso8601String(),
      'receivedAt': instance.receivedAt.toIso8601String(),
      'reportedByApp': instance.reportedByApp,
      'reportedByDevice': instance.reportedByDevice,
      'snapshotFromApp': instance.snapshotFromApp,
      'snapshot': instance.snapshot.toJson(),
    };

const _$AccessEventDtoChannelEnumMap = {
  AccessEventDtoChannel.remote: 'remote',
  AccessEventDtoChannel.ble: 'ble',
  AccessEventDtoChannel.$unknown: r'$unknown',
};

const _$AccessEventDtoDirectionEnumMap = {
  AccessEventDtoDirection.entry: 'entry',
  AccessEventDtoDirection.exit: 'exit',
  AccessEventDtoDirection.$unknown: r'$unknown',
};

const _$AccessEventDtoResultEnumMap = {
  AccessEventDtoResult.granted: 'granted',
  AccessEventDtoResult.denied: 'denied',
  AccessEventDtoResult.failed: 'failed',
  AccessEventDtoResult.$unknown: r'$unknown',
};
