import 'dart:io';

/// The app's flavors: each installs side by side and talks to its own API.
enum Flavor { dev, staging, prod }

/// Settings of the running flavor, from
/// `--dart-define-from-file=config/<flavor>.json`.
class AppConfig {
  const AppConfig({required this.flavor, required this.apiUrl});

  /// Reads the values compiled into this build.
  factory AppConfig.fromEnvironment() => AppConfig.parse(
    flavor: const String.fromEnvironment('FLAVOR'),
    apiUrl: const String.fromEnvironment('API_URL'),
  );

  /// Refuses to start without a known [flavor]: assuming dev would give a
  /// prod build the debugging tools and the simulated controllers.
  factory AppConfig.parse({required String flavor, required String apiUrl}) {
    if (flavor.isEmpty) {
      throw StateError(
        'FLAVOR is not set: build with '
        '--dart-define-from-file=config/<flavor>.json',
      );
    }
    final known = Flavor.values.asNameMap()[flavor];
    if (known == null) {
      throw StateError('Unknown FLAVOR "$flavor": dev, staging or prod');
    }
    return AppConfig(
      flavor: known,
      apiUrl: apiUrl.isNotEmpty ? apiUrl : _localApi(),
    );
  }

  final Flavor flavor;

  /// Base URL of the Bluty API, without a trailing slash.
  final String apiUrl;

  /// Log viewer and verbose logs: dev and staging (field tests with an ESP32),
  /// never prod.
  bool get hasDebugTools => flavor != Flavor.prod;

  /// The API on your machine: the Android emulator reaches it at 10.0.2.2, the
  /// iOS simulator at localhost. A physical phone needs the machine's IP in
  /// config/dev.json.
  static String _localApi() =>
      Platform.isAndroid ? 'http://10.0.2.2:3000' : 'http://localhost:3000';
}
