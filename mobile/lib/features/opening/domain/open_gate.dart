import 'dart:async';

import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/bluetooth_gateway.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'open_gate.freezed.dart';

/// Where an opening is (frame 11's steps after "Controlador encontrado").
enum OpeningStep {
  /// Connecting, subscribing to the answers and reading the nonce.
  connecting,

  /// The command sent; waiting for the controller's signed answer.
  verifying,
}

/// Why it didn't open; each one is an event result for the backend
/// (ADR-0011).
enum OpeningFailure {
  /// Couldn't connect, read or write: `ble_connection_failed`.
  notConnected,

  /// No answer that checks out in time: `timeout`. The gate may still have
  /// opened (a lost notification).
  noAnswer,

  /// The controller said no, signed: `controller_rejected`.
  rejected,

  /// The controller accepted, but couldn't reach the gate's actuator:
  /// `actuator_unreachable`.
  actuatorUnreachable,

  /// The controller accepted, but the actuator refused: `actuator_rejected`.
  actuatorRejected,
}

@freezed
sealed class OpeningOutcome with _$OpeningOutcome {
  const factory OpeningOutcome.opened() = GateOpened;

  const factory OpeningOutcome.failed(
    OpeningFailure failure, {

    /// The controller's verdict, when it answered.
    ControllerStatus? status,
  }) = GateNotOpened;
}

/// Opens through the controller at [deviceId] as ADR-0011 says: connect,
/// subscribe, read the nonce, write [command] signed with [secret], and take
/// the first answer signed for that nonce and that command. Answers that
/// don't check out are ignored: a forged one, or one recorded and replayed
/// by a fake controller (the command, with its fresh event, is new each
/// time), can't make it report an opening. Always disconnects.
Future<OpeningOutcome> openGate({
  required BluetoothGateway bluetooth,
  required String deviceId,
  required String secret,
  required OpeningCommand command,
  void Function(OpeningStep step)? onStep,
  Duration connectTimeout = BlutyBle.connectTimeout,
  Duration answerTimeout = BlutyBle.answerTimeout,
}) async {
  final key = controllerKey(secret);
  onStep?.call(OpeningStep.connecting);
  final ControllerLink link;
  try {
    link = await bluetooth.connect(deviceId, timeout: connectTimeout);
  } on BluetoothFailure {
    return const OpeningOutcome.failed(OpeningFailure.notConnected);
  }
  Future<ControllerStatus?>? answer;
  try {
    try {
      await link.subscribe();
      final nonce = await link.readNonce();
      // A real controller hands out 16 random bytes: anything else isn't one
      // to talk to (and a zero nonce is what unsigned-for answers use).
      if (nonce.length != BlutyBle.nonceLength || nonce.every((b) => b == 0)) {
        return const OpeningOutcome.failed(OpeningFailure.notConnected);
      }
      final bytes = encodeCommand(command, nonce: nonce, key: key);
      final mac = commandMacOf(bytes);
      // Listening before the write: the answers aren't buffered. Hanging up
      // without an answer that checks out is no answer.
      answer = link.results
          .map(
            (result) =>
                readResult(result, nonce: nonce, key: key, commandMac: mac),
          )
          .firstWhere((status) => status != null, orElse: () => null)
          .catchError((Object _) => null);
      onStep?.call(OpeningStep.verifying);
      await link.writeCommand(bytes);
    } on BluetoothFailure {
      // Nobody waits for an answer any more.
      answer?.ignore();
      return const OpeningOutcome.failed(OpeningFailure.notConnected);
    }
    // The wait starts once the command is written (ADR-0011): a long write
    // doesn't eat into it.
    return switch (await answer.timeout(answerTimeout, onTimeout: () => null)) {
      null => const OpeningOutcome.failed(OpeningFailure.noAnswer),
      ControllerStatus.ok => const OpeningOutcome.opened(),
      final status => OpeningOutcome.failed(switch (status) {
        ControllerStatus.actuatorUnreachable =>
          OpeningFailure.actuatorUnreachable,
        ControllerStatus.actuatorRejected => OpeningFailure.actuatorRejected,
        _ => OpeningFailure.rejected,
      }, status: status),
    };
  } finally {
    await link.disconnect();
  }
}
