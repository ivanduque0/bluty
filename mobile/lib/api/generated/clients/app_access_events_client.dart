// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/direction.dart';
import '../models/event_page_dto.dart';
import '../models/report_events_dto.dart';
import '../models/report_events_response_dto.dart';
import '../models/result.dart';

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

  /// The unit's access log, newest first, for its primary members: every attempt of its.
  /// members, with the same filters as the CMS log.
  ///
  /// [cursor] - From the previous page's `nextCursor`.
  ///
  /// [from] - Inclusive.
  ///
  /// [to] - Exclusive.
  ///
  /// [search] - Name or phone of the person, or part of it. Names match ignoring accents and case.
  /// ("maria" finds "María"); phones by their digits, in any format ("0412-123-4567").
  @GET('/app/contracts/{contractId}/units/{unitId}/events')
  Future<EventPageDto> appUnitEventsList({
    @Path('contractId') required String contractId,
    @Path('unitId') required String unitId,
    @Query('result') Result? result,
    @Query('direction') Direction? direction,
    @Query('cursor') String? cursor,
    @Query('limit') num? limit,
    @Query('gateId') String? gateId,
    @Query('membershipId') String? membershipId,
    @Query('from') DateTime? from,
    @Query('to') DateTime? to,
    @Query('search') String? search,
  });
}
