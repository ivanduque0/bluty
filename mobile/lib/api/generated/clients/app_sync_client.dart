// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/sync_response_dto.dart';

part 'app_sync_client.g.dart';

@RestApi()
abstract class AppSyncClient {
  factory AppSyncClient(Dio dio, {String? baseUrl}) = _AppSyncClient;

  /// Permissions, schedules and controller secrets for offline (BLE) opening. Call it on.
  /// login and in the background; without a sync for `validityDays`, the app must refuse.
  /// BLE opens. Records the sync time on the device. Not cacheable: it carries secrets.
  ///
  /// The device identifier is compared on the server and never returned. On.
  /// DEVICE_MISMATCH (or 401) the app must log out and wipe local data, secrets included.
  ///
  /// [xDeviceIdentifier] - Same value sent on login (ANDROID_ID / Keychain UUID, ADR-0007).
  @GET('/app/sync')
  Future<SyncResponseDto> appSyncSync({
    @Header('X-Device-Identifier') required String xDeviceIdentifier,
  });
}
