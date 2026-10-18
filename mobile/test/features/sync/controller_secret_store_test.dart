import 'package:bluty/features/sync/data/controller_secret_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockStorage extends Mock implements FlutterSecureStorage;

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

  test('a failed write deletes none of the previous secrets', () async {
    final storage = _MockStorage();
    when(storage.readAll)
        .thenAnswer((_) async => {'controller_secret_ctl1': 's1'});
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => storage.write(
        key: 'controller_secret_ctl3',
        value: any(named: 'value'),
      ),
    ).thenThrow(PlatformException(code: 'keystore'));
    when(() => storage.delete(key: any(named: 'key'))).thenAnswer((_) async {});

    await expectLater(
      ControllerSecretStore(storage).replaceAll({'ctl2': 's2', 'ctl3': 's3'}),
      throwsA(isA<PlatformException>()),
    );

    verifyNever(() => storage.delete(key: any(named: 'key')));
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
