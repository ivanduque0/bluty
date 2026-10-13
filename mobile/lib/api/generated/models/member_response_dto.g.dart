// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MemberResponseDto _$MemberResponseDtoFromJson(Map<String, dynamic> json) =>
    _MemberResponseDto(
      role: MemberResponseDtoRole.fromJson(json['role'] as String),
      scheduleMode: MemberResponseDtoScheduleMode.fromJson(
        json['scheduleMode'] as String,
      ),
      schedule: (json['schedule'] as List<dynamic>)
          .map((e) => ScheduleWindowDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      suspendedBy: json['suspendedBy'] == null
          ? null
          : MemberResponseDtoSuspendedBy.fromJson(
              json['suspendedBy'] as String,
            ),
      id: json['id'] as String,
      unitId: json['unitId'] as String,
      suspended: json['suspended'] as bool,
      suspendedAt: json['suspendedAt'] == null
          ? null
          : DateTime.parse(json['suspendedAt'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      user: MemberUserDto.fromJson(json['user'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$MemberResponseDtoToJson(
  _MemberResponseDto instance,
) => <String, dynamic>{
  'role': _$MemberResponseDtoRoleEnumMap[instance.role]!,
  'scheduleMode':
      _$MemberResponseDtoScheduleModeEnumMap[instance.scheduleMode]!,
  'schedule': instance.schedule.map((e) => e.toJson()).toList(),
  'suspendedBy': _$MemberResponseDtoSuspendedByEnumMap[instance.suspendedBy],
  'id': instance.id,
  'unitId': instance.unitId,
  'suspended': instance.suspended,
  'suspendedAt': instance.suspendedAt?.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
  'user': instance.user.toJson(),
};

const _$MemberResponseDtoRoleEnumMap = {
  MemberResponseDtoRole.primary: 'primary',
  MemberResponseDtoRole.secondary: 'secondary',
  MemberResponseDtoRole.employee: 'employee',
  MemberResponseDtoRole.$unknown: r'$unknown',
};

const _$MemberResponseDtoScheduleModeEnumMap = {
  MemberResponseDtoScheduleMode.always: 'always',
  MemberResponseDtoScheduleMode.scheduled: 'scheduled',
  MemberResponseDtoScheduleMode.$unknown: r'$unknown',
};

const _$MemberResponseDtoSuspendedByEnumMap = {
  MemberResponseDtoSuspendedBy.cmsUser: 'cms_user',
  MemberResponseDtoSuspendedBy.member: 'member',
  MemberResponseDtoSuspendedBy.$unknown: r'$unknown',
};
