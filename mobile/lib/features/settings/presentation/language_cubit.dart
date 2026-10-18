import 'dart:async';

import 'package:bluty/features/settings/domain/app_language.dart';
import 'package:bluty/features/settings/domain/settings_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// The app's language: the one chosen on the phone, or null to follow the
/// phone's. App-wide: the `MaterialApp` follows it.
@lazySingleton
class LanguageCubit extends Cubit<AppLanguage?> {
  LanguageCubit(this._settings) : super(null);

  final SettingsRepository _settings;
  StreamSubscription<AppLanguage?>? _subscription;

  /// Completes once the stored choice is known, so the app can start in it.
  Future<void> watch() {
    final known = Completer<void>();
    unawaited(_subscription?.cancel());
    _subscription = _settings.watchLanguage().listen(
      (language) {
        emit(language);
        if (!known.isCompleted) known.complete();
      },
      onError: (Object _) {
        // Unreadable: keep following the phone.
        if (!known.isCompleted) known.complete();
      },
    );
    return known.future;
  }

  Future<void> choose(AppLanguage language) => _settings.setLanguage(language);

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
