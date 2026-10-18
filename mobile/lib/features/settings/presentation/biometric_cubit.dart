import 'dart:async';

import 'package:bluty/features/settings/domain/biometric_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:talker_flutter/talker_flutter.dart';

part 'biometric_cubit.freezed.dart';

@freezed
abstract class BiometricState with _$BiometricState {
  const factory BiometricState({
    @Default(false) bool available,
    @Default(false) bool enabled,

    /// False until both are known.
    @Default(false) bool loaded,
  }) = _BiometricState;

  const BiometricState._();

  /// Turning it on needs a fingerprint / face to confirm; turning it off is
  /// always possible, or a phone that lost them would be stuck with it.
  bool get canChange => loaded && (available || enabled);
}

/// The "fingerprint / Face ID to open" switch. Changing it asks for the
/// fingerprint / face first, both ways, so nobody else holding the phone can
/// turn it off; only when the phone no longer has one can it be turned off
/// without asking.
@injectable
class BiometricCubit extends Cubit<BiometricState> {
  BiometricCubit(this._biometrics, this._talker)
    : super(const BiometricState());

  final BiometricRepository _biometrics;
  final Talker _talker;
  StreamSubscription<bool>? _enabled;

  Future<void> load() async {
    final available = await _biometrics.isAvailable;
    // Closed while asking (the profile was left): nothing to follow anymore.
    if (isClosed) return;
    await _enabled?.cancel();
    _enabled = _biometrics.watchEnabled().listen(
      (enabled) => emit(
        state.copyWith(available: available, enabled: enabled, loaded: true),
      ),
      onError: (Object error) {
        _talker.warning('Biometric setting unreadable (${error.runtimeType})');
        emit(state.copyWith(available: available, loaded: true));
      },
    );
  }

  /// Asks the phone again (e.g. back from its settings, where a fingerprint
  /// may have been set up or removed).
  Future<void> refreshAvailability() async {
    final available = await _biometrics.isAvailable;
    if (!isClosed && state.loaded) emit(state.copyWith(available: available));
  }

  /// [reason] is shown in the system prompt.
  Future<void> toggle(String reason) async {
    if (!state.canChange) return;
    final turnOn = !state.enabled;
    // Without a fingerprint / face there is nothing to confirm with.
    if (state.available && !await _biometrics.confirm(reason)) return;
    try {
      await _biometrics.setEnabled(enabled: turnOn);
      // Any storage error: the switch stays as stored, and it's logged.
      // ignore: avoid_catches_without_on_clauses
    } catch (error) {
      _talker.warning('Biometric setting not saved (${error.runtimeType})');
    }
  }

  @override
  Future<void> close() async {
    await _enabled?.cancel();
    await super.close();
  }
}
