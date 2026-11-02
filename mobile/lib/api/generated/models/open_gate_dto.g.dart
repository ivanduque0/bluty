// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'open_gate_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OpenGateDto _$OpenGateDtoFromJson(Map<String, dynamic> json) => _OpenGateDto(
  direction: OpenGateDtoDirection.fromJson(json['direction'] as String),
  eventId: json['eventId'] as String,
  membershipId: json['membershipId'] as String,
);

Map<String, dynamic> _$OpenGateDtoToJson(_OpenGateDto instance) =>
    <String, dynamic>{
      'direction': _$OpenGateDtoDirectionEnumMap[instance.direction]!,
      'eventId': instance.eventId,
      'membershipId': instance.membershipId,
    };

const _$OpenGateDtoDirectionEnumMap = {
  OpenGateDtoDirection.entry: 'entry',
  OpenGateDtoDirection.exit: 'exit',
  OpenGateDtoDirection.$unknown: r'$unknown',
};
