import 'dart:async';

import 'package:bluty/features/auth/data/device_identity.dart';
import 'package:bluty/features/events/domain/access_attempt.dart';
import 'package:bluty/features/events/domain/event_queue.dart';
import 'package:bluty/features/opening/domain/access_decision.dart';
import 'package:bluty/features/opening/domain/access_policy.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/bluetooth_gateway.dart';
import 'package:bluty/features/opening/domain/open_gate.dart';
import 'package:bluty/features/opening/domain/opening_membership.dart';
import 'package:bluty/features/opening/domain/opening_repository.dart';
import 'package:bluty/features/settings/domain/biometric_repository.dart';
import 'package:bluty/features/sync/domain/sync_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

part 'opening_cubit.freezed.dart';

/// A gate of a controller found nearby, chosen to open (frame 08).
@freezed
abstract class OpeningRequest with _$OpeningRequest {
  const factory OpeningRequest({
    required String controllerId,

    /// The device seen, to connect to.
    required String deviceId,
    required String? controllerName,
    required String contractName,
    required String gateId,
    required String gateName,

    /// The membership it opens with.
    required String membershipId,
    required OpenDirection direction,

    /// A locked gate touched, to see why: never opens it.
    @Default(false) bool explainOnly,
  }) = _OpeningRequest;
}

@freezed
sealed class OpeningState with _$OpeningState {
  /// Checking the access again, and the fingerprint / Face ID.
  const factory OpeningState.checking() = OpeningChecking;

  /// Frame 11.
  const factory OpeningState.connecting(OpeningStep step) = OpeningInProgress;

  /// Frame 12, opened [at] (the phone's clock).
  const factory OpeningState.opened({required DateTime at}) = OpeningOpened;

  /// The "No se pudo abrir" screen.
  const factory OpeningState.failed(OpeningFailure failure) =
      OpeningUnsuccessful;

  /// Frames 13, 21 and 22: the person may not open it now.
  const factory OpeningState.denied(
    AccessDenied decision,
    OpeningMembership? membership,
  ) = OpeningDenied;

  /// The fingerprint / Face ID not confirmed: back to the list.
  const factory OpeningState.cancelled() = OpeningCancelled;
}

/// Opens a gate over Bluetooth: the access checked again now (it may have
/// changed since the list), the fingerprint / Face ID first when it's on,
/// then ADR-0011's exchange with the controller. Every attempt asked for
/// goes to the access log, even if the screen was left meanwhile (S6).
@injectable
class OpeningCubit extends Cubit<OpeningState> {
  OpeningCubit(
    this._bluetooth,
    this._opening,
    this._sync,
    this._biometrics,
    this._device,
    this._events,
  ) : super(const OpeningState.checking());

  final BluetoothGateway _bluetooth;
  final OpeningRepository _opening;
  final SyncRepository _sync;
  final BiometricRepository _biometrics;
  final DeviceIdentity _device;
  final EventQueue _events;

  OpeningRequest? _request;
  String _biometricReason = '';

  /// The last command sent; its `eventId` is the attempt's.
  @visibleForTesting
  OpeningCommand? lastCommand;

  Future<void> start(
    OpeningRequest request, {
    required String biometricReason,
  }) async {
    _request = request;
    _biometricReason = biometricReason;
    await _open(request);
  }

  /// "Reintentar".
  Future<void> retry() async {
    if (_request case final request?) await _open(request);
  }

  Future<void> _open(OpeningRequest request) async {
    _emit(const OpeningState.checking());

    final memberships = await _opening.memberships();
    final validity = await _sync.validity();
    final membership = memberships
        .where((m) => m.id == request.membershipId)
        .firstOrNull;
    final now = DateTime.now();
    final decision = membership == null || validity == null
        ? const AccessDenied(DenialReason.gateNotInContract)
        : evaluateBluetoothAccess(
            membership: membership,
            gateId: request.gateId,
            validity: validity,
            now: now,
          );
    if (decision case final AccessDenied denied) {
      // Only looking at why it's locked isn't an attempt.
      if (!request.explainOnly) {
        await _log(
          request,
          membership,
          AttemptResult.denied,
          AttemptReason.ofDenial(denied.reason),
          occurredAt: now,
        );
      }
      return _emit(OpeningState.denied(denied, membership));
    }
    // Touched to see why it was locked, and it isn't any more: back to the
    // list (now up to date), never opening it unasked.
    if (request.explainOnly) return _emit(const OpeningState.cancelled());

    if (await _biometrics.watchEnabled().first &&
        !await _biometrics.confirm(_biometricReason)) {
      return _emit(const OpeningState.cancelled());
    }

    // Without a usable key there's nothing to sign with: a sync brings it.
    final secret = await _opening.controllerSecret(request.controllerId);
    if (secret == null || !_usableKey(secret)) {
      await _log(
        request,
        membership,
        AttemptResult.failed,
        secret == null ? AttemptReason.missingKey : AttemptReason.invalidKey,
        occurredAt: DateTime.now(),
      );
      return _emit(const OpeningState.failed(OpeningFailure.rejected));
    }

    final occurredAt = DateTime.now();
    final command = lastCommand = OpeningCommand(
      gateId: request.gateId,
      membershipId: request.membershipId,
      deviceIdentifier: await _device.identifier,
      direction: request.direction,
      occurredAt: occurredAt.toUtc(),
      eventId: const Uuid().v4(),
    );
    final outcome = await openGate(
      bluetooth: _bluetooth,
      deviceId: request.deviceId,
      secret: secret,
      command: command,
      onStep: (step) => _emit(OpeningState.connecting(step)),
    );
    await _log(
      request,
      membership,
      outcome is GateNotOpened ? AttemptResult.failed : AttemptResult.granted,
      switch (outcome) {
        GateOpened() => null,
        GateNotOpened(:final failure) => AttemptReason.ofFailure(failure),
      },
      occurredAt: occurredAt,
      eventId: command.eventId,
    );
    _emit(switch (outcome) {
      GateOpened() => OpeningState.opened(at: occurredAt),
      GateNotOpened(:final failure) => OpeningState.failed(failure),
    });
  }

  /// Records the attempt, then uploads what's waiting without making the
  /// screen wait for it. [eventId] is the command's, when one was sent.
  Future<void> _log(
    OpeningRequest request,
    OpeningMembership? membership,
    AttemptResult result,
    AttemptReason? reason, {
    required DateTime occurredAt,
    String? eventId,
  }) async {
    await _events.record(
      AccessAttempt(
        eventId: eventId ?? const Uuid().v4(),
        gateId: request.gateId,
        membershipId: request.membershipId,
        direction: request.direction,
        result: result,
        reason: reason,
        occurredAt: occurredAt.toUtc(),
        gateName: request.gateName,
        // A membership gone from the data leaves only the list's names.
        unitLabel: membership?.unitLabel ?? '',
        contractName: membership?.contractName ?? request.contractName,
      ),
    );
    unawaited(_events.upload());
  }

  /// 32 bytes once decoded (ADR-0011).
  static bool _usableKey(String secret) {
    try {
      return controllerKey(secret).length == 32;
    } on FormatException {
      return false;
    }
  }

  void _emit(OpeningState state) {
    if (!isClosed) emit(state);
  }
}
