// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_member_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AddMemberDto _$AddMemberDtoFromJson(Map<String, dynamic> json) =>
    _AddMemberDto(
      role: AddMemberDtoRole.fromJson(json['role'] as String),
      phone: json['phone'] as String,
      fullName: json['fullName'] as String?,
      email: json['email'] as String?,
      schedule: (json['schedule'] as List<dynamic>?)
          ?.map((e) => ScheduleWindowDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$AddMemberDtoToJson(_AddMemberDto instance) =>
    <String, dynamic>{
      'role': _$AddMemberDtoRoleEnumMap[instance.role]!,
      'phone': instance.phone,
      'fullName': instance.fullName,
      'email': instance.email,
      'schedule': instance.schedule?.map((e) => e.toJson()).toList(),
    };

const _$AddMemberDtoRoleEnumMap = {
  AddMemberDtoRole.primary: 'primary',
  AddMemberDtoRole.secondary: 'secondary',
  AddMemberDtoRole.employee: 'employee',
  AddMemberDtoRole.$unknown: r'$unknown',
};
