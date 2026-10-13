// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'phone_lookup_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PhoneLookupResponseDto _$PhoneLookupResponseDtoFromJson(
  Map<String, dynamic> json,
) => _PhoneLookupResponseDto(
  phone: json['phone'] as String,
  existingUserName: json['existingUserName'] as String?,
  alreadyInUnit: json['alreadyInUnit'] as bool,
);

Map<String, dynamic> _$PhoneLookupResponseDtoToJson(
  _PhoneLookupResponseDto instance,
) => <String, dynamic>{
  'phone': instance.phone,
  'existingUserName': instance.existingUserName,
  'alreadyInUnit': instance.alreadyInUnit,
};
