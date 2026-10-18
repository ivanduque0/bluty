import 'package:bluty/api/generated/bluty_api.dart';
import 'package:bluty/api/generated/models/app_membership_dto.dart';
import 'package:bluty/api/generated/models/app_membership_dto_role.dart';
import 'package:bluty/api/generated/models/app_profile_dto.dart';
import 'package:bluty/core/network/offline.dart';
import 'package:bluty/core/result.dart';
import 'package:bluty/features/auth/domain/auth_failure.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/domain/profile_repository.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// The profile straight from `GET /app/auth/me`, until stage 2's sync.
@LazySingleton(as: ProfileRepository)
class ApiProfileRepository implements ProfileRepository {
  ApiProfileRepository(this._api);

  final BlutyApi _api;

  @override
  Future<Result<Profile, AuthFailure>> profile() async {
    try {
      return Result.ok((await _api.appAuth.appAuthMe()).toDomain());
    } on DioException catch (error) {
      return Result.failure(
        error.isOffline ? AuthFailure.offline : AuthFailure.unknown,
      );
    }
  }
}

/// The API's DTOs stop here: nothing past `data` sees them.
extension on AppProfileDto {
  Profile toDomain() => Profile(
    user: ProfileUser(id: user.id, fullName: user.fullName, phone: user.phone),
    memberships: [for (final membership in memberships) membership.toDomain()],
  );
}

extension on AppMembershipDto {
  Membership toDomain() => Membership(
    id: id,
    role: switch (role) {
      AppMembershipDtoRole.primary => MemberRole.primary,
      AppMembershipDtoRole.secondary => MemberRole.secondary,
      AppMembershipDtoRole.employee => MemberRole.employee,
      AppMembershipDtoRole.$unknown => MemberRole.unknown,
    },
    suspended: suspended,
    unitId: unit.id,
    unitLabel: unit.label,
    contractId: contract.id,
    contractName: contract.name,
    contractTimezone: contract.timezone,
  );
}
