import 'package:bluty/api/generated/models/app_membership_contract_dto.dart';
import 'package:bluty/api/generated/models/app_membership_dto.dart';
import 'package:bluty/api/generated/models/app_membership_dto_role.dart';
import 'package:bluty/api/generated/models/app_membership_unit_dto.dart';
import 'package:bluty/api/generated/models/app_profile_device_dto.dart';
import 'package:bluty/api/generated/models/app_profile_device_dto_platform.dart';
import 'package:bluty/api/generated/models/app_profile_dto.dart';
import 'package:bluty/api/generated/models/app_profile_user_dto.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/sync/domain/sync_validity.dart';

/// `GET /app/auth/me`, as the API returns it.
final profileDto = AppProfileDto(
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

/// The profile as Inicio reads it from the local database, synced an hour
/// before the tests run: a fixed date would show the expiring-data warning
/// (and move Inicio's layout) once it got close.
final profile = Profile(
  user: const ProfileUser(
    id: 'u1',
    fullName: 'María Pérez',
    phone: '+584121234567',
  ),
  memberships: const [
    Membership(
      id: 'm1',
      role: MemberRole.primary,
      suspended: false,
      unitId: 'un1',
      unitLabel: 'Apto 301',
      contractId: 'c1',
      contractName: 'Torres del Parque',
      contractTimezone: 'America/Caracas',
    ),
  ],
  validity: SyncValidity(
    syncedAt: DateTime.now().toUtc().subtract(const Duration(hours: 1)),
    validityDays: 7,
  ),
);
