// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_user_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MemberUserDto _$MemberUserDtoFromJson(Map<String, dynamic> json) =>
    _MemberUserDto(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String?,
    );

Map<String, dynamic> _$MemberUserDtoToJson(_MemberUserDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fullName': instance.fullName,
      'phone': instance.phone,
      'email': instance.email,
    };
