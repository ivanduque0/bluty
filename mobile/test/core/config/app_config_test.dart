import 'package:bluty/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  AppConfig of(Flavor flavor) => AppConfig(flavor: flavor, apiUrl: '');

  test('dev and staging builds carry the debugging tools; prod never', () {
    expect(of(Flavor.dev).hasDebugTools, isTrue);
    expect(of(Flavor.staging).hasDebugTools, isTrue);
    expect(of(Flavor.prod).hasDebugTools, isFalse);
  });

  group('from the build', () {
    test('each flavor by its name, with its API', () {
      for (final flavor in Flavor.values) {
        final config = AppConfig.parse(
          flavor: flavor.name,
          apiUrl: 'https://api.bluty.app',
        );
        expect(config.flavor, flavor);
        expect(config.apiUrl, 'https://api.bluty.app');
      }
    });

    test('no API given: the one on this machine', () {
      expect(
        AppConfig.parse(flavor: 'dev', apiUrl: '').apiUrl,
        startsWith('http://'),
      );
    });

    test('no FLAVOR: it refuses to start, never assumes dev', () {
      expect(
        () => AppConfig.parse(flavor: '', apiUrl: ''),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            'FLAVOR is not set: build with '
                '--dart-define-from-file=config/<flavor>.json',
          ),
        ),
      );
    });

    test('an unknown FLAVOR: it refuses to start', () {
      expect(
        () => AppConfig.parse(flavor: 'production', apiUrl: ''),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            'Unknown FLAVOR "production": dev, staging or prod',
          ),
        ),
      );
    });
  });
}
