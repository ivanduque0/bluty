// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_membership_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppMembershipDto _$AppMembershipDtoFromJson(Map<String, dynamic> json) =>
    _AppMembershipDto(
      id: json['id'] as String,
      role: AppMembershipDtoRole.fromJson(json['role'] as String),
      suspended: json['suspended'] as bool,
      unit: AppMembershipUnitDto.fromJson(json['unit'] as Map<String, dynamic>),
      contract: AppMembershipContractDto.fromJson(
        json['contract'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$AppMembershipDtoToJson(_AppMembershipDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'role': _$AppMembershipDtoRoleEnumMap[instance.role]!,
      'suspended': instance.suspended,
      'unit': instance.unit.toJson(),
      'contract': instance.contract.toJson(),
    };

const _$AppMembershipDtoRoleEnumMap = {
  AppMembershipDtoRole.primary: 'primary',
  AppMembershipDtoRole.secondary: 'secondary',
  AppMembershipDtoRole.employee: 'employee',
  AppMembershipDtoRole.$unknown: r'$unknown',
};
