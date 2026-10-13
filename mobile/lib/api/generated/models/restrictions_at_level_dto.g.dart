// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'restrictions_at_level_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RestrictionsAtLevelDto _$RestrictionsAtLevelDtoFromJson(
  Map<String, dynamic> json,
) => _RestrictionsAtLevelDto(
  gates: (json['gates'] as List<dynamic>)
      .map((e) => GateRestrictionDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  services: (json['services'] as List<dynamic>)
      .map((e) => ServiceRestrictionDto.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$RestrictionsAtLevelDtoToJson(
  _RestrictionsAtLevelDto instance,
) => <String, dynamic>{
  'gates': instance.gates.map((e) => e.toJson()).toList(),
  'services': instance.services.map((e) => e.toJson()).toList(),
};
