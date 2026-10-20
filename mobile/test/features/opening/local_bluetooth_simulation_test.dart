import 'package:bluty/core/config/app_config.dart';
import 'package:bluty/core/database/app_database.dart';
import 'package:bluty/features/opening/data/local_bluetooth_simulation.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  LocalBluetoothSimulation simulation(Flavor flavor) =>
      LocalBluetoothSimulation(
        db,
        AppConfig(flavor: flavor, apiUrl: 'http://localhost'),
      );

  group('dev', () {
    test('off at first', () async {
      final dev = simulation(Flavor.dev);

      expect(dev.available, isTrue);
      expect(await dev.enabled(), isFalse);
      expect(await dev.watch().first, isFalse);
    });

    test('turned on, kept on the phone; and off again', () async {
      await simulation(Flavor.dev).setEnabled(on: true);

      final later = simulation(Flavor.dev);
      expect(await later.enabled(), isTrue);
      expect(await later.watch().first, isTrue);

      await later.setEnabled(on: false);
      expect(await later.enabled(), isFalse);
    });

    test('the switch follows each change', () async {
      final dev = simulation(Flavor.dev);
      final seen = <bool>[];
      final watching = dev.watch().listen(seen.add);
      await pumpEventQueue();

      await dev.setEnabled(on: true);
      await pumpEventQueue();
      await dev.setEnabled(on: false);
      await pumpEventQueue();

      expect(seen, [false, true, false]);
      await watching.cancel();
    });
  });

  for (final flavor in [Flavor.staging, Flavor.prod]) {
    test('${flavor.name}: never, even if a dev setting were there', () async {
      await db.setDeviceSetting('simulate_bluetooth', 'on');
      final other = simulation(flavor);

      expect(other.available, isFalse);
      expect(await other.enabled(), isFalse);
      expect(await other.watch().first, isFalse);

      await other.setEnabled(on: true);
      expect(await other.enabled(), isFalse);
    });
  }
}
