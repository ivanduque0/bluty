// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/restrictions_at_level_dto.dart';
import '../models/service.dart';

part 'app_member_restrictions_client.g.dart';

@RestApi()
abstract class AppMemberRestrictionsClient {
  factory AppMemberRestrictionsClient(Dio dio, {String? baseUrl}) = _AppMemberRestrictionsClient;

  /// Restrictions set for this member (not the unit's or the building's).
  @GET('/app/contracts/{contractId}/units/{unitId}/members/{membershipId}/restrictions')
  Future<RestrictionsAtLevelDto> appMemberRestrictionsList({
    @Path('contractId') required String contractId,
    @Path('unitId') required String unitId,
    @Path('membershipId') required String membershipId,
  });

  /// This member can't use this gate. Idempotent. Audited.
  @PUT('/app/contracts/{contractId}/units/{unitId}/members/{membershipId}/restrictions/gates/{gateId}')
  Future<void> appMemberRestrictionsRestrictGateFor({
    @Path('contractId') required String contractId,
    @Path('unitId') required String unitId,
    @Path('membershipId') required String membershipId,
    @Path('gateId') required String gateId,
  });

  /// Not allowed for restrictions set by the administration. Audited.
  @DELETE('/app/contracts/{contractId}/units/{unitId}/members/{membershipId}/restrictions/gates/{gateId}')
  Future<void> appMemberRestrictionsLiftGate({
    @Path('contractId') required String contractId,
    @Path('unitId') required String unitId,
    @Path('membershipId') required String membershipId,
    @Path('gateId') required String gateId,
  });

  /// This member can't use this service. Idempotent. Audited.
  @PUT('/app/contracts/{contractId}/units/{unitId}/members/{membershipId}/restrictions/services/{service}')
  Future<void> appMemberRestrictionsRestrictServiceFor({
    @Path('contractId') required String contractId,
    @Path('unitId') required String unitId,
    @Path('membershipId') required String membershipId,
    @Path('service') required Service service,
  });

  /// Not allowed for restrictions set by the administration. Audited.
  @DELETE('/app/contracts/{contractId}/units/{unitId}/members/{membershipId}/restrictions/services/{service}')
  Future<void> appMemberRestrictionsLiftService({
    @Path('contractId') required String contractId,
    @Path('unitId') required String unitId,
    @Path('membershipId') required String membershipId,
    @Path('service') required Service service,
  });
}
