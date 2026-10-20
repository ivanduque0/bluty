import 'package:bluty/core/config/app_config.dart';
import 'package:bluty/core/database/app_database.dart';
import 'package:bluty/features/opening/domain/bluetooth_simulation.dart';
import 'package:injectable/injectable.dart';

/// [BluetoothSimulation] in the local database's `DeviceSettings` (signing
/// out keeps it); only the dev flavor reads or writes it.
@LazySingleton(as: BluetoothSimulation)
class LocalBluetoothSimulation implements BluetoothSimulation {
  LocalBluetoothSimulation(this._db, this._config);

  final AppDatabase _db;
  final AppConfig _config;

  static const _key = 'simulate_bluetooth';

  @override
  bool get available => _config.flavor == Flavor.dev;

  @override
  Future<bool> enabled() async =>
      available && await _db.deviceSetting(_key) == 'on';

  @override
  Stream<bool> watch() {
    if (!available) return Stream.value(false);
    return (_db.select(_db.deviceSettings)
          ..where((row) => row.key.equals(_key)))
        .watchSingleOrNull()
        .map((row) => row?.value == 'on')
        .distinct();
  }

  @override
  Future<void> setEnabled({required bool on}) async {
    if (!available) return;
    await _db.setDeviceSetting(_key, on ? 'on' : 'off');
  }
}
