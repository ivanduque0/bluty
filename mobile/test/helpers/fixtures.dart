import 'package:bluty/api/generated/models/app_membership_contract_dto.dart';
import 'package:bluty/api/generated/models/app_membership_dto.dart';
import 'package:bluty/api/generated/models/app_membership_dto_role.dart';
import 'package:bluty/api/generated/models/app_membership_unit_dto.dart';
import 'package:bluty/api/generated/models/app_profile_device_dto.dart';
import 'package:bluty/api/generated/models/app_profile_device_dto_platform.dart';
import 'package:bluty/api/generated/models/app_profile_dto.dart';
import 'package:bluty/api/generated/models/app_profile_user_dto.dart';

final profile = AppProfileDto(
  user: const AppProfileUserDto(
    id: 'u1',
    fullName: 'María Pérez',
    phone: '+584121234567',
    email: null,
  ),
  device: AppProfileDeviceDto(
    id: 'd1',
    name: 'Pixel 8',
    platform: AppProfileDeviceDtoPlatform.android,
    boundAt: DateTime.utc(2026, 10),
  ),
  memberships: const [
    AppMembershipDto(
      id: 'm1',
      role: AppMembershipDtoRole.primary,
      suspended: false,
      unit: AppMembershipUnitDto(id: 'un1', label: 'Apto 301'),
      contract: AppMembershipContractDto(
        id: 'c1',
        name: 'Torres del Parque',
        timezone: 'America/Caracas',
      ),
    ),
  ],
);
