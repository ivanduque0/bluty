// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'phone_lookup_response_dto.freezed.dart';
part 'phone_lookup_response_dto.g.dart';

@Freezed()
abstract class PhoneLookupResponseDto with _$PhoneLookupResponseDto {
  const factory PhoneLookupResponseDto({
    /// The number as it will be stored.
    required String phone,

    /// Name of the existing account with this phone, or null if there is none (then a name.
    /// must be sent when adding). The app only gets a partial name, e.g. "María G.".
    required String? existingUserName,

    /// The person is already a member of this unit.
    required bool alreadyInUnit,
  }) = _PhoneLookupResponseDto;
  
  factory PhoneLookupResponseDto.fromJson(Map<String, Object?> json) => _$PhoneLookupResponseDtoFromJson(json);
}
