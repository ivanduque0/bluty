// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_membership_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SyncMembershipDto _$SyncMembershipDtoFromJson(
  Map<String, dynamic> json,
) => _SyncMembershipDto(
  role: SyncMembershipDtoRole.fromJson(json['role'] as String),
  scheduleMode: SyncMembershipDtoScheduleMode.fromJson(
    json['scheduleMode'] as String,
  ),
  schedule: (json['schedule'] as List<dynamic>)
      .map((e) => ScheduleWindowDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  id: json['id'] as String,
  suspended: json['suspended'] as bool,
  unit: SyncUnitDto.fromJson(json['unit'] as Map<String, dynamic>),
  contract: SyncContractDto.fromJson(json['contract'] as Map<String, dynamic>),
  access: EffectiveAccessDto.fromJson(json['access'] as Map<String, dynamic>),
);

Map<String, dynamic> _$SyncMembershipDtoToJson(_SyncMembershipDto instance) =>
    <String, dynamic>{
      'role': _$SyncMembershipDtoRoleEnumMap[instance.role]!,
      'scheduleMode':
          _$SyncMembershipDtoScheduleModeEnumMap[instance.scheduleMode]!,
      'schedule': instance.schedule.map((e) => e.toJson()).toList(),
      'id': instance.id,
      'suspended': instance.suspended,
      'unit': instance.unit.toJson(),
      'contract': instance.contract.toJson(),
      'access': instance.access.toJson(),
    };

const _$SyncMembershipDtoRoleEnumMap = {
  SyncMembershipDtoRole.primary: 'primary',
  SyncMembershipDtoRole.secondary: 'secondary',
  SyncMembershipDtoRole.employee: 'employee',
  SyncMembershipDtoRole.$unknown: r'$unknown',
};

const _$SyncMembershipDtoScheduleModeEnumMap = {
  SyncMembershipDtoScheduleMode.always: 'always',
  SyncMembershipDtoScheduleMode.scheduled: 'scheduled',
  SyncMembershipDtoScheduleMode.$unknown: r'$unknown',
};
