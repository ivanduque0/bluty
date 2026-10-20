import 'package:bluty/app/app.dart';
import 'package:bluty/core/config/app_config.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/time/time_zones.dart';
import 'package:bluty/features/auth/presentation/session/session_cubit.dart';
import 'package:bluty/features/settings/presentation/appearance_cubit.dart';
import 'package:bluty/features/settings/presentation/language_cubit.dart';
import 'package:bluty/features/sync/presentation/sync_scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:talker_bloc_logger/talker_bloc_logger.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Wires everything up and starts the app, already knowing whether there is a
/// session.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();

  final talker = getIt<Talker>();
  if (getIt<AppConfig>().hasDebugTools) {
    // Events and states only: their contents could hold personal data.
    Bloc.observer = TalkerBlocObserver(
      talker: talker,
      settings: const TalkerBlocLoggerSettings(
        printEventFullData: false,
        printStateFullData: false,
      ),
    );
  }
  FlutterError.onError = (details) =>
      talker.handle(details.exception, details.stack);

  // The time zones, for schedules in the contract's own (opening offline).
  loadTimeZones();

  // The app starts in the language and appearance chosen on the phone,
  // without a flash of the phone's own.
  await Future.wait([
    getIt<LanguageCubit>().watch(),
    getIt<AppearanceCubit>().watch(),
  ]);
  await getIt<SessionCubit>().restore();
  getIt<SyncScheduler>().start();
  runApp(const BlutyApp());
}
