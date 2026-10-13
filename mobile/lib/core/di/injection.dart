import 'package:bluty/core/di/injection.config.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

/// The only place that knows how everything is built. Classes get their
/// dependencies through their constructors; getIt is used here and when
/// creating blocs, nowhere else.
final GetIt getIt = GetIt.instance;

/// Environments for injectable: integration tests swap in fakes (e.g.
/// Bluetooth).
abstract final class Env {
  static const app = 'app';
  static const test = 'test';
}

@InjectableInit()
void configureDependencies({String environment = Env.app}) =>
    getIt.init(environment: environment);
