// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_member_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateMemberDto _$UpdateMemberDtoFromJson(Map<String, dynamic> json) =>
    _UpdateMemberDto(
      role: json['role'] == null
          ? null
          : UpdateMemberDtoRole.fromJson(json['role'] as String),
      schedule: (json['schedule'] as List<dynamic>?)
          ?.map((e) => ScheduleWindowDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$UpdateMemberDtoToJson(_UpdateMemberDto instance) =>
    <String, dynamic>{
      'role': _$UpdateMemberDtoRoleEnumMap[instance.role],
      'schedule': instance.schedule?.map((e) => e.toJson()).toList(),
    };

const _$UpdateMemberDtoRoleEnumMap = {
  UpdateMemberDtoRole.primary: 'primary',
  UpdateMemberDtoRole.secondary: 'secondary',
  UpdateMemberDtoRole.employee: 'employee',
  UpdateMemberDtoRole.$unknown: r'$unknown',
};
