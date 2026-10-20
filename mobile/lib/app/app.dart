import 'dart:async';

import 'package:bluty/app/debug_logs_button.dart';
import 'package:bluty/app/router.dart';
import 'package:bluty/core/config/app_config.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/theme/bluty_theme.dart';
import 'package:bluty/features/auth/presentation/session/session_cubit.dart';
import 'package:bluty/features/settings/domain/app_appearance.dart';
import 'package:bluty/features/settings/domain/app_language.dart';
import 'package:bluty/features/settings/presentation/appearance_cubit.dart';
import 'package:bluty/features/settings/presentation/language_cubit.dart';
import 'package:bluty/features/sync/presentation/sync_scheduler.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// The theme the app takes for the [appearance] chosen in "Mi perfil".
ThemeMode themeModeOf(AppAppearance appearance) => switch (appearance) {
  AppAppearance.system => ThemeMode.system,
  AppAppearance.light => ThemeMode.light,
  AppAppearance.dark => ThemeMode.dark,
};

class BlutyApp extends StatefulWidget {
  const BlutyApp({super.key});

  @override
  State<BlutyApp> createState() => _BlutyAppState();
}

class _BlutyAppState extends State<BlutyApp> {
  final SessionCubit _session = getIt<SessionCubit>();
  late final GoRouter _router = createRouter(_session);
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: getIt<SyncScheduler>().appResumed,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: _session),
      BlocProvider.value(value: getIt<LanguageCubit>()),
      BlocProvider.value(value: getIt<AppearanceCubit>()),
    ],
    child: BlocBuilder<LanguageCubit, AppLanguage?>(
      builder: (context, language) =>
          BlocBuilder<AppearanceCubit, AppAppearance>(
            builder: (context, appearance) => _app(language, appearance),
          ),
    ),
  );

  /// Null [language]: the phone's (falling back to the first supported one).
  Widget _app(AppLanguage? language, AppAppearance appearance) =>
      MaterialApp.router(
        onGenerateTitle: (context) => AppLocalizations.of(context).appName,
        locale: language == null ? null : Locale(language.code),
        themeMode: themeModeOf(appearance),
        routerConfig: _router,
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          // Country names in the login's code picker.
          CountryLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: BlutyTheme.light(),
        darkTheme: BlutyTheme.dark(),
        builder: (context, child) => DebugLogsOverlay(
          enabled: getIt<AppConfig>().hasDebugTools,
          onOpen: () {
            final talker = getIt<Talker>();
            unawaited(_router.push(LogsRoute(talker).location, extra: talker));
          },
          child: child!,
        ),
      );
}
