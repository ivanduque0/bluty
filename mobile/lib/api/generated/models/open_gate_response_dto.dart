// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'open_gate_response_dto_result.dart';

part 'open_gate_response_dto.freezed.dart';
part 'open_gate_response_dto.g.dart';

@Freezed()
abstract class OpenGateResponseDto with _$OpenGateResponseDto {
  const factory OpenGateResponseDto({
    /// granted: the controller opened the gate. denied: the access rules refused it. failed: it didn't open.
    required OpenGateResponseDtoResult result,

    /// Null for `granted`. `denied`: the access rule that refused it (e.g. outside_schedule,.
    /// service_restricted, membership_suspended). `failed`: controller_offline (no controller.
    /// of the gate online, nothing sent), controller_timeout (no reply in 15 s; the log may.
    /// still turn it into granted if the controller reports later), actuator_unreachable or.
    /// actuator_rejected (the controller's).
    required String? reason,
    required String eventId,
  }) = _OpenGateResponseDto;
  
  factory OpenGateResponseDto.fromJson(Map<String, Object?> json) => _$OpenGateResponseDtoFromJson(json);
}
