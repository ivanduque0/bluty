import 'dart:async';

import 'package:bluty/core/result.dart';
import 'package:bluty/features/auth/domain/auth_repository.dart';
import 'package:bluty/features/auth/domain/signed_out_reason.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/remote_opening/domain/remote_opening.dart';
import 'package:bluty/features/remote_opening/domain/remote_opening_repository.dart';
import 'package:bluty/features/settings/domain/biometric_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

part 'remote_opening_cubit.freezed.dart';

/// A gate of the active contract, chosen to open over the internet.
@freezed
abstract class RemoteOpeningRequest with _$RemoteOpeningRequest {
  const factory RemoteOpeningRequest({
    required String gateId,
    required String gateName,

    /// The membership it opens with.
    required String membershipId,
    required String contractName,
    required OpenDirection direction,
  }) = _RemoteOpeningRequest;
}

@freezed
sealed class RemoteOpeningState with _$RemoteOpeningState {
  /// The fingerprint / Face ID, when it's on.
  const factory RemoteOpeningState.checking() = RemoteOpeningChecking;

  /// Waiting for the backend and the gate's controller.
  const factory RemoteOpeningState.opening() = RemoteOpeningInProgress;

  /// Opened [at] (the phone's clock, when the answer came).
  const factory RemoteOpeningState.opened({required DateTime at}) =
      RemoteOpeningOpened;

  /// The access rules refused it.
  const factory RemoteOpeningState.denied(RemoteDenialReason reason) =
      RemoteOpeningDenied;

  /// Allowed, but it didn't open (or this version can't tell).
  const factory RemoteOpeningState.failed(RemoteFailureReason reason) =
      RemoteOpeningUnsuccessful;

  /// The phone couldn't reach the server, or got no answer.
  const factory RemoteOpeningState.offline() = RemoteOpeningOffline;

  /// The server refused the request itself.
  const factory RemoteOpeningState.error(RemoteOpeningFailure failure) =
      RemoteOpeningError;

  /// The fingerprint / Face ID not confirmed: back to the list.
  const factory RemoteOpeningState.cancelled() = RemoteOpeningCancelled;
}

/// Opens a gate over the internet (ADR-0015): the fingerprint / Face ID
/// first when it's on, then the backend, which checks the rules with current
/// data, asks the controller and records the attempt. Nothing goes to the
/// phone's access log (that's for Bluetooth openings).
@injectable
class RemoteOpeningCubit extends Cubit<RemoteOpeningState> {
  RemoteOpeningCubit(this._remote, this._biometrics, this._auth)
    : super(const RemoteOpeningState.checking());

  final RemoteOpeningRepository _remote;
  final BiometricRepository _biometrics;
  final AuthRepository _auth;

  RemoteOpeningRequest? _request;
  String _biometricReason = '';

  /// The attempt's command, sent again as it is by [retry].
  RemoteOpeningCommand? _command;

  Future<void> start(
    RemoteOpeningRequest request, {
    required String biometricReason,
  }) {
    _request = request;
    _biometricReason = biometricReason;
    return openAgain();
  }

  /// A new attempt (a new `eventId`), confirmed again: after a result, the
  /// first one is over.
  Future<void> openAgain() async {
    final request = _request;
    if (request == null) return;
    _emit(const RemoteOpeningState.checking());
    if (await _biometrics.watchEnabled().first &&
        !await _biometrics.confirm(_biometricReason)) {
      return _emit(const RemoteOpeningState.cancelled());
    }
    final command = _command = RemoteOpeningCommand(
      gateId: request.gateId,
      membershipId: request.membershipId,
      direction: request.direction,
      eventId: const Uuid().v4(),
    );
    await _send(command);
  }

  /// "Reintentar" the same attempt (its `eventId`) when no outcome came: the
  /// backend joins its wait or answers what it stored, never opening twice.
  Future<void> retry() async {
    if (_command case final command?) await _send(command);
  }

  Future<void> _send(RemoteOpeningCommand command) async {
    _emit(const RemoteOpeningState.opening());
    final result = await _remote.open(command);
    _emit(switch (result) {
      Ok(value: RemoteOpened()) => RemoteOpeningState.opened(
        at: DateTime.now(),
      ),
      Ok(value: RemoteDenied(:final reason)) => RemoteOpeningState.denied(
        reason,
      ),
      Ok(value: RemoteFailed(:final reason)) => RemoteOpeningState.failed(
        reason,
      ),
      Ok(value: RemoteUnknown()) => const RemoteOpeningState.failed(
        RemoteFailureReason.unknown,
      ),
      Failure(failure: RemoteOpeningFailure.offline) =>
        const RemoteOpeningState.offline(),
      Failure(:final failure) => RemoteOpeningState.error(failure),
    });
    // The number is bound to another phone now: this session is over, as
    // sync does it, and the login screen says why.
    if (result case Failure(failure: RemoteOpeningFailure.deviceMismatch)) {
      await _auth.signOut(SignedOutReason.deviceReleased);
    }
  }

  void _emit(RemoteOpeningState state) {
    if (!isClosed) emit(state);
  }
}
