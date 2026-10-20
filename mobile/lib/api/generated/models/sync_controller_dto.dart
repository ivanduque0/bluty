// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'sync_controller_dto.freezed.dart';
part 'sync_controller_dto.g.dart';

@Freezed()
abstract class SyncControllerDto with _$SyncControllerDto {
  const factory SyncControllerDto({
    required String id,
    required String contractId,

    /// As the CMS shows it: the app titles the gates found nearby with it.
    required String name,

    /// Name to look for when scanning BLE.
    required String bleName,

    /// Key for the BLE challenge–response (ADR-0004). Store it in secure storage (Keychain /.
    /// Keystore) and wipe it on logout or DEVICE_MISMATCH.
    required String secret,

    /// Gates this controller can open.
    required List<String> gateIds,
  }) = _SyncControllerDto;
  
  factory SyncControllerDto.fromJson(Map<String, Object?> json) => _$SyncControllerDtoFromJson(json);
}
