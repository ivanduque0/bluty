// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_page_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EventPageDto _$EventPageDtoFromJson(Map<String, dynamic> json) =>
    _EventPageDto(
      items: (json['items'] as List<dynamic>)
          .map((e) => AccessEventDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextCursor: json['nextCursor'] as String?,
    );

Map<String, dynamic> _$EventPageDtoToJson(_EventPageDto instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': instance.nextCursor,
    };
