import 'package:bluty/features/sync/data/controller_secret_store.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ControllerSecretStore store;

  setUp(() {
    // The plugin's in-memory fake: nothing reaches a real Keychain.
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    store = ControllerSecretStore(const FlutterSecureStorage());
  });

  test('keeps each controller secret and reads it back', () async {
    await store.replaceAll({'ctl1': 's1', 'ctl2': 's2'});

    expect(await store.read('ctl1'), 's1');
    expect(await store.read('ctl2'), 's2');
    expect(await store.read('ctl3'), isNull);
  });

  test('replacing drops the secrets of controllers no longer synced', () async {
    await store.replaceAll({'ctl1': 's1', 'ctl2': 's2'});

    await store.replaceAll({'ctl2': 's2-new'});

    expect(await store.read('ctl1'), isNull);
    expect(await store.read('ctl2'), 's2-new');
  });

  test('clearing forgets every secret but leaves the session alone', () async {
    await store.replaceAll({'ctl1': 's1'});

    await store.clear();

    expect(await store.read('ctl1'), isNull);
    const storage = FlutterSecureStorage();
    expect(await storage.read(key: 'access_token'), 'access');
    expect(await storage.read(key: 'refresh_token'), 'refresh');
  });
}
