// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'effective_access_dto.dart';
import 'schedule_window_dto.dart';
import 'sync_contract_dto.dart';
import 'sync_membership_dto_role.dart';
import 'sync_membership_dto_schedule_mode.dart';
import 'sync_unit_dto.dart';

part 'sync_membership_dto.freezed.dart';
part 'sync_membership_dto.g.dart';

@Freezed()
abstract class SyncMembershipDto with _$SyncMembershipDto {
  const factory SyncMembershipDto({
    required SyncMembershipDtoRole role,

    /// "always": no time limit. "scheduled": only within `schedule`.
    required SyncMembershipDtoScheduleMode scheduleMode,

    /// Weekly windows in the contract's time zone. Evaluated by the app at the time of the open.
    required List<ScheduleWindowDto> schedule,
    required String id,

    /// The app shows that access is suspended when the member tries to open.
    required bool suspended,
    required SyncUnitDto unit,
    required SyncContractDto contract,

    /// Gates and services after combining contract, unit and member restrictions.
    required EffectiveAccessDto access,
  }) = _SyncMembershipDto;
  
  factory SyncMembershipDto.fromJson(Map<String, Object?> json) => _$SyncMembershipDtoFromJson(json);
}
