// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/open_gate_dto.dart';
import '../models/open_gate_response_dto.dart';

part 'app_remote_opening_client.g.dart';

@RestApi()
abstract class AppRemoteOpeningClient {
  factory AppRemoteOpeningClient(Dio dio, {String? baseUrl}) = _AppRemoteOpeningClient;

  /// Opens a gate over the internet, through its controller (ADR-0015). Waits for the.
  /// controller's reply, up to 15 s, and answers granted, denied or failed with a reason.
  /// Every attempt is recorded in the access log by the backend: the app doesn't queue it.
  /// Safe to retry with the same eventId: nothing is sent again; a retry while the first.
  /// request still waits gets the same reply, a later one the stored outcome.
  /// Limited to 10 requests per minute per user.
  ///
  /// [xDeviceIdentifier] - Same value sent on login (ADR-0007).
  @POST('/app/gates/{gateId}/open')
  Future<OpenGateResponseDto> appGatesOpen({
    @Path('gateId') required String gateId,
    @Header('X-Device-Identifier') required String xDeviceIdentifier,
    @Body() required OpenGateDto body,
  });
}
