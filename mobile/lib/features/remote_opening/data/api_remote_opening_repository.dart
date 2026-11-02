import 'package:bluty/api/generated/clients/app_remote_opening_client.dart';
import 'package:bluty/api/generated/models/open_gate_dto.dart';
import 'package:bluty/api/generated/models/open_gate_dto_direction.dart';
import 'package:bluty/api/generated/models/open_gate_response_dto_result.dart';
import 'package:bluty/core/network/offline.dart';
import 'package:bluty/core/result.dart';
import 'package:bluty/features/auth/data/device_identity.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/remote_opening/domain/remote_opening.dart';
import 'package:bluty/features/remote_opening/domain/remote_opening_repository.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// [RemoteOpeningRepository] over `POST /app/gates/{gateId}/open`.
@LazySingleton(as: RemoteOpeningRepository)
class ApiRemoteOpeningRepository implements RemoteOpeningRepository {
  /// The app's [dio] (its token and logs), cloned with a longer
  /// [receiveTimeout]: the generated client takes no per-call options, and
  /// the app's 15 s equal the server's wait, so the answer would be cut off
  /// right when it comes.
  ApiRemoteOpeningRepository(Dio dio, this._device, this._talker)
    : _client = AppRemoteOpeningClient(
        dio.clone(
          options: dio.options.copyWith(receiveTimeout: receiveTimeout),
        ),
      );

  /// The server waits up to 15 s for the controller; some margin for the
  /// network on top.
  static const receiveTimeout = Duration(seconds: 25);

  final AppRemoteOpeningClient _client;
  final DeviceIdentity _device;
  final Talker _talker;

  @override
  Future<Result<RemoteOpeningOutcome, RemoteOpeningFailure>> open(
    RemoteOpeningCommand command,
  ) async {
    try {
      final response = await _client.appGatesOpen(
        gateId: command.gateId,
        xDeviceIdentifier: await _device.identifier,
        body: OpenGateDto(
          direction: switch (command.direction) {
            OpenDirection.entry => OpenGateDtoDirection.entry,
            OpenDirection.exit => OpenGateDtoDirection.exit,
          },
          eventId: command.eventId,
          membershipId: command.membershipId,
        ),
      );
      return Result.ok(switch (response.result) {
        OpenGateResponseDtoResult.granted =>
          const RemoteOpeningOutcome.opened(),
        OpenGateResponseDtoResult.denied => RemoteOpeningOutcome.denied(
          RemoteDenialReason.fromCode(response.reason),
        ),
        OpenGateResponseDtoResult.failed => RemoteOpeningOutcome.failed(
          RemoteFailureReason.fromCode(response.reason),
        ),
        OpenGateResponseDtoResult.$unknown =>
          const RemoteOpeningOutcome.unknown(),
      });
    } on DioException catch (error) {
      return _failed(_failureOf(error), error);
      // An answer it can't read, or no device identifier.
      // ignore: avoid_catches_without_on_clauses
    } catch (error) {
      return _failed(RemoteOpeningFailure.unexpected, error);
    }
  }

  static RemoteOpeningFailure _failureOf(DioException error) {
    if (error.isOffline) return RemoteOpeningFailure.offline;
    final body = error.response?.data;
    final code = body is Map ? body['code'] : null;
    return switch ((error.response?.statusCode, code)) {
      (404, 'MEMBERSHIP_NOT_FOUND') => RemoteOpeningFailure.membershipNotFound,
      (404, 'GATE_NOT_FOUND') => RemoteOpeningFailure.gateNotFound,
      (409, 'DEVICE_MISMATCH') => RemoteOpeningFailure.deviceMismatch,
      (409, 'EVENT_ID_TAKEN') => RemoteOpeningFailure.eventIdTaken,
      (429, _) => RemoteOpeningFailure.tooManyAttempts,
      _ => RemoteOpeningFailure.unexpected,
    };
  }

  /// Only the error's type and status: its text may quote the answer.
  Result<RemoteOpeningOutcome, RemoteOpeningFailure> _failed(
    RemoteOpeningFailure failure,
    Object error,
  ) {
    final status = error is DioException
        ? ' ${error.response?.statusCode}'
        : '';
    _talker.warning(
      'Remote opening failed: ${failure.name} (${error.runtimeType}$status)',
    );
    return Result.failure(failure);
  }
}
