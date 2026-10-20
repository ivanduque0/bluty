/// Dev only: simulated controllers instead of the phone's Bluetooth, to try
/// the opening flow without a controller.
abstract interface class BluetoothSimulation {
  /// Only the dev flavor offers it.
  bool get available;

  /// Whether to simulate now; never outside dev.
  Future<bool> enabled();

  /// [enabled] now and after each change.
  Stream<bool> watch();

  /// Kept on the phone; does nothing outside dev.
  Future<void> setEnabled({required bool on});
}
