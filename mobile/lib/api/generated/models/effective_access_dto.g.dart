// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'effective_access_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EffectiveAccessDto _$EffectiveAccessDtoFromJson(Map<String, dynamic> json) =>
    _EffectiveAccessDto(
      gates: (json['gates'] as List<dynamic>)
          .map((e) => GateAccessDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      services: (json['services'] as List<dynamic>)
          .map((e) => ServiceAccessDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$EffectiveAccessDtoToJson(_EffectiveAccessDto instance) =>
    <String, dynamic>{
      'gates': instance.gates.map((e) => e.toJson()).toList(),
      'services': instance.services.map((e) => e.toJson()).toList(),
    };
