import 'dart:async';

import 'package:bluty/features/settings/domain/app_appearance.dart';
import 'package:bluty/features/settings/domain/settings_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Light, dark, or the phone's. App-wide: the `MaterialApp` follows it.
@lazySingleton
class AppearanceCubit extends Cubit<AppAppearance> {
  AppearanceCubit(this._settings) : super(AppAppearance.system);

  final SettingsRepository _settings;
  StreamSubscription<AppAppearance>? _subscription;

  /// Completes once the stored choice is known, so the app starts in it
  /// (no flash of the other theme).
  Future<void> watch() {
    final known = Completer<void>();
    unawaited(_subscription?.cancel());
    _subscription = _settings.watchAppearance().listen(
      (appearance) {
        emit(appearance);
        if (!known.isCompleted) known.complete();
      },
      onError: (Object _) {
        // Unreadable: keep following the phone.
        if (!known.isCompleted) known.complete();
      },
    );
    return known.future;
  }

  Future<void> choose(AppAppearance appearance) =>
      _settings.setAppearance(appearance);

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
