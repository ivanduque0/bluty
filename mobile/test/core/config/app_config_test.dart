import 'package:bluty/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  AppConfig of(Flavor flavor) => AppConfig(flavor: flavor, apiUrl: '');

  test('dev and staging builds carry the debugging tools; prod never', () {
    expect(of(Flavor.dev).hasDebugTools, isTrue);
    expect(of(Flavor.staging).hasDebugTools, isTrue);
    expect(of(Flavor.prod).hasDebugTools, isFalse);
  });
}
