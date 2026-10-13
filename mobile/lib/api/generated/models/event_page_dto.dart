// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'access_event_dto.dart';

part 'event_page_dto.freezed.dart';
part 'event_page_dto.g.dart';

@Freezed()
abstract class EventPageDto with _$EventPageDto {
  const factory EventPageDto({
    /// Newest first.
    required List<AccessEventDto> items,

    /// Pass as `cursor` for the next page; null on the last one.
    required String? nextCursor,
  }) = _EventPageDto;
  
  factory EventPageDto.fromJson(Map<String, Object?> json) => _$EventPageDtoFromJson(json);
}
