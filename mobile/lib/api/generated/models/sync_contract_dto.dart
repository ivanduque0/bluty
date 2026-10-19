// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'sync_contract_dto.freezed.dart';
part 'sync_contract_dto.g.dart';

@Freezed()
abstract class SyncContractDto with _$SyncContractDto {
  const factory SyncContractDto({
    required String id,
    required String name,

    /// IANA time zone in which the schedule is evaluated.
    required String timezone,

    /// How many primary members a unit may have. Suspended members count; a removed one.
    /// frees the slot.
    required num maxPrimaryPerUnit,

    /// How many secondary members a unit may have (shown to primaries when adding one).
    required num maxSecondaryPerUnit,

    /// How many employees a unit may have.
    required num maxEmployeePerUnit,
  }) = _SyncContractDto;
  
  factory SyncContractDto.fromJson(Map<String, Object?> json) => _$SyncContractDtoFromJson(json);
}
