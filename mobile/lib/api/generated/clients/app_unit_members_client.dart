// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/add_member_dto.dart';
import '../models/member_response_dto.dart';
import '../models/phone_lookup_response_dto.dart';
import '../models/update_member_dto.dart';

part 'app_unit_members_client.g.dart';

@RestApi()
abstract class AppUnitMembersClient {
  factory AppUnitMembersClient(Dio dio, {String? baseUrl}) = _AppUnitMembersClient;

  /// Members of the unit, primaries included (read-only for them), ordered by name.
  @GET('/app/contracts/{contractId}/units/{unitId}/members')
  Future<List<MemberResponseDto>> appMembersList({
    @Path('contractId') required String contractId,
    @Path('unitId') required String unitId,
  });

  /// Add a secondary member or employee. Same limits as the CMS. Audited.
  @POST('/app/contracts/{contractId}/units/{unitId}/members')
  Future<MemberResponseDto> appMembersAdd({
    @Path('contractId') required String contractId,
    @Path('unitId') required String unitId,
    @Body() required AddMemberDto body,
  });

  /// First step of adding a member. An existing account is shown by a partial name.
  /// ("María G."), enough to recognise them without revealing names from phone numbers.
  /// Limited to 20 lookups per hour per user.
  ///
  /// [phone] - Numbers without a country code are read as Venezuelan.
  @GET('/app/contracts/{contractId}/units/{unitId}/members/lookup')
  Future<PhoneLookupResponseDto> appMembersLookup({
    @Path('contractId') required String contractId,
    @Path('unitId') required String unitId,
    @Query('phone') required String phone,
  });

  /// Change between secondary and employee, and/or the schedule. Audited.
  @PATCH('/app/contracts/{contractId}/units/{unitId}/members/{membershipId}')
  Future<MemberResponseDto> appMembersUpdate({
    @Path('contractId') required String contractId,
    @Path('unitId') required String unitId,
    @Path('membershipId') required String membershipId,
    @Body() required UpdateMemberDto body,
  });

  /// Remove a secondary member or employee from the unit (soft delete). Audited.
  @DELETE('/app/contracts/{contractId}/units/{unitId}/members/{membershipId}')
  Future<void> appMembersRemove({
    @Path('contractId') required String contractId,
    @Path('unitId') required String unitId,
    @Path('membershipId') required String membershipId,
  });

  /// The member can't open gates until reactivated. Audited.
  @POST('/app/contracts/{contractId}/units/{unitId}/members/{membershipId}/suspend')
  Future<MemberResponseDto> appMembersSuspend({
    @Path('contractId') required String contractId,
    @Path('unitId') required String unitId,
    @Path('membershipId') required String membershipId,
  });

  /// Not allowed when the administration suspended the member. Audited.
  @POST('/app/contracts/{contractId}/units/{unitId}/members/{membershipId}/reactivate')
  Future<MemberResponseDto> appMembersReactivate({
    @Path('contractId') required String contractId,
    @Path('unitId') required String unitId,
    @Path('membershipId') required String membershipId,
  });
}
