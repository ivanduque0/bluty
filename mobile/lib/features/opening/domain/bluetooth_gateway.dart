import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'bluetooth_gateway.freezed.dart';

/// Whether the phone can use Bluetooth now.
enum RadioState {
  ready,

  /// Turned off.
  off,

  /// No permission (Bluetooth; location on Android 11 and older).
  denied,

  /// This phone has no Bluetooth LE.
  unsupported,

  /// Not known yet (e.g. right after start on iOS).
  unknown,
}

/// A controller advertising the opening service.
@freezed
abstract class SeenController with _$SeenController {
  const factory SeenController({
    required String deviceId,

    /// Its `bleName` (from the scan response); null if not received.
    required String? name,

    /// Signal strength, dBm.
    required int? rssi,
  }) = _SeenController;
}

/// Bluetooth failed (couldn't connect, read or write): the event's
/// `ble_connection_failed`.
class BluetoothFailure implements Exception {
  const BluetoothFailure(this.step);

  /// What failed, for the logs ("connect", "read nonce", …); never data.
  final String step;

  @override
  String toString() => 'BluetoothFailure($step)';
}

/// The phone's Bluetooth LE, as the opening protocol needs it (ADR-0011).
/// The real one talks to controllers; a fake one plays a controller.
abstract interface class BluetoothGateway {
  Future<RadioState> state();

  /// Asks for the permission; true if granted.
  Future<bool> requestPermission();

  /// Asks the system to turn Bluetooth on where it allows it (Android); false
  /// where it doesn't (iOS: only the person can, in the settings).
  Future<bool> turnOn();

  /// The app's page in the phone's settings (a permission denied for good).
  Future<void> openSettings();

  /// Controllers advertising the opening service, as they're seen, until
  /// [timeout] or until the stream is cancelled.
  Stream<SeenController> scan({required Duration timeout});

  /// Throws [BluetoothFailure] if it can't connect within [timeout].
  Future<ControllerLink> connect(String deviceId, {required Duration timeout});
}

/// One connection to a controller, for one exchange. Each step throws
/// [BluetoothFailure] when it fails.
abstract interface class ControllerLink {
  /// Subscribes to the Result notifications; they arrive on [results].
  Future<void> subscribe();

  Stream<Uint8List> get results;

  /// A fresh nonce for this connection.
  Future<Uint8List> readNonce();

  /// Writes the command (a long write: it's longer than one packet).
  Future<void> writeCommand(Uint8List command);

  /// Never throws.
  Future<void> disconnect();
}
