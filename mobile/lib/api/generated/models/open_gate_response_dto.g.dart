// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'open_gate_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OpenGateResponseDto _$OpenGateResponseDtoFromJson(Map<String, dynamic> json) =>
    _OpenGateResponseDto(
      result: OpenGateResponseDtoResult.fromJson(json['result'] as String),
      reason: json['reason'] as String?,
      eventId: json['eventId'] as String,
    );

Map<String, dynamic> _$OpenGateResponseDtoToJson(
  _OpenGateResponseDto instance,
) => <String, dynamic>{
  'result': _$OpenGateResponseDtoResultEnumMap[instance.result]!,
  'reason': instance.reason,
  'eventId': instance.eventId,
};

const _$OpenGateResponseDtoResultEnumMap = {
  OpenGateResponseDtoResult.granted: 'granted',
  OpenGateResponseDtoResult.denied: 'denied',
  OpenGateResponseDtoResult.failed: 'failed',
  OpenGateResponseDtoResult.$unknown: r'$unknown',
};
