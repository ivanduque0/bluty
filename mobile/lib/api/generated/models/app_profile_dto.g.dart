// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_profile_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppProfileDto _$AppProfileDtoFromJson(Map<String, dynamic> json) =>
    _AppProfileDto(
      user: AppProfileUserDto.fromJson(json['user'] as Map<String, dynamic>),
      device: AppProfileDeviceDto.fromJson(
        json['device'] as Map<String, dynamic>,
      ),
      memberships: (json['memberships'] as List<dynamic>)
          .map((e) => AppMembershipDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$AppProfileDtoToJson(_AppProfileDto instance) =>
    <String, dynamic>{
      'user': instance.user.toJson(),
      'device': instance.device.toJson(),
      'memberships': instance.memberships.map((e) => e.toJson()).toList(),
    };
