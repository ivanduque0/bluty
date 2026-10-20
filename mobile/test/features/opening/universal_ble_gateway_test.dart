import 'dart:async';

import 'package:bluty/features/opening/data/universal_ble_gateway.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/bluetooth_gateway.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:universal_ble/universal_ble.dart';

/// The phone's Bluetooth stack: scans start when the test lets them.
class _Platform extends Mock implements UniversalBlePlatform {
  final calls = <String>[];
  final results = StreamController<BleDevice>.broadcast();
  Completer<void> started = Completer();

  @override
  Stream<BleDevice> get scanStream => results.stream;

  @override
  Future<void> startScan({
    ScanFilter? scanFilter,
    PlatformConfig? platformConfig,
  }) async {
    await started.future;
    calls.add('start');
  }

  @override
  Future<void> stopScan() async => calls.add('stop');
}

void main() {
  late _Platform platform;
  late UniversalBleGateway gateway;

  setUp(() {
    platform = _Platform();
    UniversalBle.setInstance(platform);
    gateway = UniversalBleGateway(Talker());
  });

  test('cancelled while the scan is still starting: it stops once started, '
      'so the phone never keeps scanning', () async {
    final scan = gateway.scan(timeout: BlutyBle.scanTimeout).listen((_) {});
    await pumpEventQueue();

    final cancelled = scan.cancel();
    platform.started.complete();
    await cancelled;

    expect(platform.calls, ['start', 'stop']);
  });

  test("only Bluty's controllers, until the timeout ends the scan", () async {
    platform.started.complete();
    final seen = <SeenController>[];
    final done = Completer<void>();
    gateway
        .scan(timeout: const Duration(milliseconds: 50))
        .listen(seen.add, onDone: done.complete);
    await pumpEventQueue();

    platform.results
      ..add(
        BleDevice(
          deviceId: 'd-lobby',
          name: 'BLUTY-AAAAAAAAAAAA',
          rssi: -50,
          services: const [BlutyBle.service],
        ),
      )
      ..add(BleDevice(deviceId: 'd-tv', name: 'Living room TV', rssi: -40));
    await done.future;

    expect(seen, const [
      SeenController(
        deviceId: 'd-lobby',
        name: 'BLUTY-AAAAAAAAAAAA',
        rssi: -50,
      ),
    ]);
    expect(platform.calls, ['start', 'stop']);
  });
}
