// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_profile_user_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppProfileUserDto _$AppProfileUserDtoFromJson(Map<String, dynamic> json) =>
    _AppProfileUserDto(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String?,
    );

Map<String, dynamic> _$AppProfileUserDtoToJson(_AppProfileUserDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fullName': instance.fullName,
      'phone': instance.phone,
      'email': instance.email,
    };
