import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:bluty/core/di/injection.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/bluetooth_gateway.dart';
import 'package:injectable/injectable.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:universal_ble/universal_ble.dart';

/// [BluetoothGateway] over the phone's Bluetooth LE (universal_ble). Logs
/// only which step failed and the error's type: never nonces, commands or
/// keys. Reached through `SwitchingBluetoothGateway` (dev can simulate).
@LazySingleton(env: [Env.app])
class UniversalBleGateway implements BluetoothGateway {
  UniversalBleGateway(this._talker);

  final Talker _talker;

  @override
  Future<RadioState> state() async {
    try {
      final availability = await UniversalBle.getBluetoothAvailabilityState();
      return switch (availability) {
        AvailabilityState.poweredOn =>
          await UniversalBle.hasPermissions()
              ? RadioState.ready
              : RadioState.denied,
        AvailabilityState.poweredOff => RadioState.off,
        AvailabilityState.unauthorized => RadioState.denied,
        AvailabilityState.unsupported => RadioState.unsupported,
        AvailabilityState.unknown ||
        AvailabilityState.resetting => RadioState.unknown,
      };
    } on Object catch (error) {
      _talker.warning('Bluetooth state unknown (${error.runtimeType})');
      return RadioState.unknown;
    }
  }

  @override
  Future<bool> requestPermission() async {
    try {
      // Throws when the person denies it.
      await UniversalBle.requestPermissions();
      return true;
    } on Object {
      return false;
    }
  }

  @override
  Future<bool> turnOn() async {
    if (!Platform.isAndroid) return false;
    try {
      return await UniversalBle.enableBluetooth();
    } on Object {
      return false;
    }
  }

  @override
  Future<void> openSettings() => openAppSettings();

  @override
  Stream<SeenController> scan({required Duration timeout}) {
    late final StreamController<SeenController> controller;
    StreamSubscription<BleDevice>? results;
    Timer? stop;
    var finished = false;

    // Once: closing the stream cancels it too, and `stopScan` is global, so a
    // second one could stop a newer scan.
    Future<void> finish() async {
      if (finished) return;
      finished = true;
      stop?.cancel();
      await results?.cancel();
      try {
        await UniversalBle.stopScan();
      } on Object {
        // Already stopped, or Bluetooth went off.
      }
      if (!controller.isClosed) await controller.close();
    }

    controller = StreamController<SeenController>(
      onListen: () async {
        results = UniversalBle.scanStream.listen((device) {
          // The filter asks for the service; the name in the scan response
          // is what the app matches against its synced controllers.
          if (!device.services.contains(BlutyBle.service) &&
              !(device.name?.startsWith('BLUTY-') ?? false)) {
            return;
          }
          controller.add(
            SeenController(
              deviceId: device.deviceId,
              name: device.name,
              rssi: device.rssi,
            ),
          );
        });
        stop = Timer(timeout, () => unawaited(finish()));
        try {
          await UniversalBle.startScan(
            scanFilter: ScanFilter(withServices: [BlutyBle.service]),
          );
        } on Object catch (error) {
          _talker.warning('Bluetooth scan failed (${error.runtimeType})');
          controller.addError(const BluetoothFailure('scan'));
          await finish();
        }
      },
      onCancel: finish,
    );
    return controller.stream;
  }

  @override
  Future<ControllerLink> connect(
    String deviceId, {
    required Duration timeout,
  }) async {
    try {
      await UniversalBle.connect(deviceId, timeout: timeout);
      await UniversalBle.discoverServices(deviceId);
    } on Object catch (error) {
      _talker.warning('Bluetooth connect failed (${error.runtimeType})');
      unawaited(_UniversalLink(deviceId, _talker).disconnect());
      throw const BluetoothFailure('connect');
    }
    if (Platform.isAndroid) {
      try {
        await UniversalBle.requestMtu(deviceId, BlutyBle.mtu);
      } on Object {
        // A smaller MTU still works: the command goes as a long write.
      }
    }
    return _UniversalLink(deviceId, _talker);
  }
}

class _UniversalLink implements ControllerLink {
  _UniversalLink(this._deviceId, this._talker);

  final String _deviceId;
  final Talker _talker;

  @override
  Stream<Uint8List> get results =>
      UniversalBle.characteristicValueStream(_deviceId, BlutyBle.result);

  @override
  Future<void> subscribe() => _step(
    'subscribe',
    () => UniversalBle.subscribeNotifications(
      _deviceId,
      BlutyBle.service,
      BlutyBle.result,
    ),
  );

  @override
  Future<Uint8List> readNonce() => _step(
    'read nonce',
    () => UniversalBle.read(_deviceId, BlutyBle.service, BlutyBle.nonce),
  );

  @override
  Future<void> writeCommand(Uint8List command) => _step(
    'write',
    () => UniversalBle.write(
      _deviceId,
      BlutyBle.service,
      BlutyBle.command,
      command,
    ),
  );

  @override
  Future<void> disconnect() async {
    try {
      await UniversalBle.disconnect(_deviceId);
    } on Object {
      // Already gone.
    }
  }

  Future<T> _step<T>(String step, Future<T> Function() action) async {
    try {
      return await action();
    } on Object catch (error) {
      _talker.warning('Bluetooth $step failed (${error.runtimeType})');
      throw BluetoothFailure(step);
    }
  }
}
