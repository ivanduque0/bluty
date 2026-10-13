// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'event_snapshot_dto.freezed.dart';
part 'event_snapshot_dto.g.dart';

@Freezed()
abstract class EventSnapshotDto with _$EventSnapshotDto {
  const factory EventSnapshotDto({
    required String userFullName,
    required String userPhone,
    required String unitLabel,
    required String contractName,
    required String gateName,
  }) = _EventSnapshotDto;
  
  factory EventSnapshotDto.fromJson(Map<String, Object?> json) => _$EventSnapshotDtoFromJson(json);
}
