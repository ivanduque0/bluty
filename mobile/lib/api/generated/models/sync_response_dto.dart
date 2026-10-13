// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'sync_controller_dto.dart';
import 'sync_membership_dto.dart';

part 'sync_response_dto.freezed.dart';
part 'sync_response_dto.g.dart';

@Freezed()
abstract class SyncResponseDto with _$SyncResponseDto {
  const factory SyncResponseDto({
    /// Ordered by building name, then unit label.
    required List<SyncMembershipDto> memberships,
    required List<SyncControllerDto> controllers,
    required DateTime syncedAt,

    /// BLE opens are refused this many days after `syncedAt` until the app syncs again.
    required num validityDays,
  }) = _SyncResponseDto;
  
  factory SyncResponseDto.fromJson(Map<String, Object?> json) => _$SyncResponseDtoFromJson(json);
}
