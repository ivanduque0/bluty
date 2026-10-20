import 'package:bluty/features/opening/domain/bluetooth_gateway.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'bluetooth_readiness_cubit.freezed.dart';

@freezed
abstract class BluetoothReadinessState with _$BluetoothReadinessState {
  const factory BluetoothReadinessState({
    /// Null until checked.
    RadioState? radio,

    /// Asking the person or the system.
    @Default(false) bool busy,
  }) = _BluetoothReadinessState;
}

/// Whether the phone can use Bluetooth to open, and "Activar Bluetooth"
/// (frame 19): asks for the permission or to turn it on, or opens the phone's
/// settings when the app can't.
@injectable
class BluetoothReadinessCubit extends Cubit<BluetoothReadinessState> {
  BluetoothReadinessCubit(this._bluetooth)
    : super(const BluetoothReadinessState());

  final BluetoothGateway _bluetooth;

  /// Asked for the permission already: after a "no", only the settings can
  /// give it (Android's second prompt is often silent; iOS never asks again).
  bool _asked = false;

  Future<RadioState> check() async {
    final radio = await _bluetooth.state();
    if (!isClosed) emit(BluetoothReadinessState(radio: radio));
    return radio;
  }

  Future<void> fix() async {
    final radio = state.radio;
    if (state.busy ||
        radio == null ||
        radio == RadioState.ready ||
        radio == RadioState.unsupported) {
      return;
    }
    emit(state.copyWith(busy: true));
    switch (radio) {
      case RadioState.denied || RadioState.unknown:
        // A first "no" stays here; asked again, the settings.
        final granted = await _bluetooth.requestPermission();
        if (!granted && _asked) await _bluetooth.openSettings();
        _asked = true;
      case RadioState.off:
        // Android asks the person to turn it on; iOS can't from an app.
        if (!await _bluetooth.turnOn()) await _bluetooth.openSettings();
      case RadioState.ready || RadioState.unsupported:
        break;
    }
    await check();
  }
}
