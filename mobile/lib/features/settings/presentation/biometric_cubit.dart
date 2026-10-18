import 'dart:async';

import 'package:bluty/features/settings/domain/biometric_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'biometric_cubit.freezed.dart';

@freezed
abstract class BiometricState with _$BiometricState {
  const factory BiometricState({
    @Default(false) bool available,
    @Default(false) bool enabled,

    /// False until both are known.
    @Default(false) bool loaded,
  }) = _BiometricState;
}

/// The "fingerprint / Face ID to open" switch. Changing it, either way, asks
/// for the fingerprint / face first: nobody else holding the phone can turn
/// it off.
@injectable
class BiometricCubit extends Cubit<BiometricState> {
  BiometricCubit(this._biometrics) : super(const BiometricState());

  final BiometricRepository _biometrics;
  StreamSubscription<bool>? _enabled;

  Future<void> load() async {
    final available = await _biometrics.isAvailable;
    // Closed while asking (the profile was left): nothing to follow anymore.
    if (isClosed) return;
    await _enabled?.cancel();
    _enabled = _biometrics.watchEnabled().listen(
      (enabled) => emit(
        BiometricState(available: available, enabled: enabled, loaded: true),
      ),
    );
  }

  /// [reason] is shown in the system prompt.
  Future<void> toggle(String reason) async {
    if (!state.loaded || !state.available) return;
    if (!await _biometrics.confirm(reason)) return;
    await _biometrics.setEnabled(enabled: !state.enabled);
  }

  @override
  Future<void> close() async {
    await _enabled?.cancel();
    await super.close();
  }
}
