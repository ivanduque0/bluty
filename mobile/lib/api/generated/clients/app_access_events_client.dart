// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/event_page_dto.dart';
import '../models/report_events_dto.dart';
import '../models/report_events_response_dto.dart';

part 'app_access_events_client.g.dart';

@RestApi()
abstract class AppAccessEventsClient {
  factory AppAccessEventsClient(Dio dio, {String? baseUrl}) = _AppAccessEventsClient;

  /// Upload BLE attempts queued while offline, up to 100 at a time. Safe to retry: each.
  /// event is stored once (ADR-0003). Each gets its own result; remove every event from the.
  /// queue whatever its status.
  ///
  /// [xDeviceIdentifier] - Same value sent on login (ADR-0007).
  @POST('/app/events/batch')
  Future<ReportEventsResponseDto> appEventsBatch({
    @Header('X-Device-Identifier') required String xDeviceIdentifier,
    @Body() required ReportEventsDto body,
  });

  /// The user's own access history, newest first.
  ///
  /// [cursor] - From the previous page's `nextCursor`.
  @GET('/app/events')
  Future<EventPageDto> appEventsHistory({
    @Query('cursor') String? cursor,
    @Query('limit') num? limit,
  });
}
