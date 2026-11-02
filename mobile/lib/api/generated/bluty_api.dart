// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';

import 'clients/app_unit_members_client.dart';
import 'clients/app_auth_client.dart';
import 'clients/app_member_restrictions_client.dart';
import 'clients/app_sync_client.dart';
import 'clients/app_access_events_client.dart';
import 'clients/app_remote_opening_client.dart';

/// Bluty API `v0.1.0`.
///
/// Access control platform: CMS administration, mobile app and gate controllers. Design and decisions: docs/architecture.md and docs/adr/ in the repository.
class BlutyApi {
  BlutyApi(
    Dio dio, {
    String? baseUrl,
  })  : _dio = dio,
        _baseUrl = baseUrl;

  final Dio _dio;
  final String? _baseUrl;

  static String get version => '0.1.0';

  AppUnitMembersClient? _appUnitMembers;
  AppAuthClient? _appAuth;
  AppMemberRestrictionsClient? _appMemberRestrictions;
  AppSyncClient? _appSync;
  AppAccessEventsClient? _appAccessEvents;
  AppRemoteOpeningClient? _appRemoteOpening;

  AppUnitMembersClient get appUnitMembers => _appUnitMembers ??= AppUnitMembersClient(_dio, baseUrl: _baseUrl);

  AppAuthClient get appAuth => _appAuth ??= AppAuthClient(_dio, baseUrl: _baseUrl);

  AppMemberRestrictionsClient get appMemberRestrictions => _appMemberRestrictions ??= AppMemberRestrictionsClient(_dio, baseUrl: _baseUrl);

  AppSyncClient get appSync => _appSync ??= AppSyncClient(_dio, baseUrl: _baseUrl);

  AppAccessEventsClient get appAccessEvents => _appAccessEvents ??= AppAccessEventsClient(_dio, baseUrl: _baseUrl);

  AppRemoteOpeningClient get appRemoteOpening => _appRemoteOpening ??= AppRemoteOpeningClient(_dio, baseUrl: _baseUrl);
}
