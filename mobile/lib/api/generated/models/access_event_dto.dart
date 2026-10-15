// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'access_event_dto_channel.dart';
import 'access_event_dto_direction.dart';
import 'access_event_dto_result.dart';
import 'event_snapshot_dto.dart';

part 'access_event_dto.freezed.dart';
part 'access_event_dto.g.dart';

@Freezed()
abstract class AccessEventDto with _$AccessEventDto {
  const factory AccessEventDto({
    required AccessEventDtoChannel channel,

    /// Entering or leaving, as chosen in the app. Null for events recorded before it was sent.
    required AccessEventDtoDirection? direction,
    required AccessEventDtoResult result,
    required String id,
    required String gateId,
    required String membershipId,
    required String? reason,

    /// When it happened (phone clock).
    required DateTime occurredAt,

    /// When the backend got the first report.
    required DateTime receivedAt,
    required bool reportedByApp,
    required bool reportedByDevice,

    /// False while only the controller reported it: names were filled in by the backend.
    required bool snapshotFromApp,
    required EventSnapshotDto snapshot,
  }) = _AccessEventDto;
  
  factory AccessEventDto.fromJson(Map<String, Object?> json) => _$AccessEventDtoFromJson(json);
}
