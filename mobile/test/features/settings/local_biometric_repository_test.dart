import 'dart:async';

import 'package:bluty/core/database/app_database.dart';
import 'package:bluty/features/settings/data/local_biometric_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mocktail/mocktail.dart';

class _MockLocalAuth extends Mock implements LocalAuthentication;

void main() {
  late _MockLocalAuth auth;
  late AppDatabase db;
  late LocalBiometricRepository repository;

  setUp(() {
    auth = _MockLocalAuth();
    db = AppDatabase(NativeDatabase.memory());
    repository = LocalBiometricRepository(auth, db);
  });
  tearDown(() => db.close());

  void prompt({required String reason, bool confirms = true}) => when(
    () => auth.authenticate(
      localizedReason: reason,
      biometricOnly: true,
      persistAcrossBackgrounding: true,
    ),
  ).thenAnswer((_) async => confirms);

  group('available', () {
    test('with a fingerprint or face set up on the phone', () async {
      when(auth.getAvailableBiometrics)
          .thenAnswer((_) async => [BiometricType.fingerprint]);

      expect(await repository.isAvailable, isTrue);
    });

    test('not without one', () async {
      when(auth.getAvailableBiometrics).thenAnswer((_) async => []);

      expect(await repository.isAvailable, isFalse);
    });

    test('not when the phone cannot say', () async {
      when(auth.getAvailableBiometrics).thenThrow(
        const LocalAuthException(
          code: LocalAuthExceptionCode.noBiometricHardware,
        ),
      );

      expect(await repository.isAvailable, isFalse);
    });
  });

  group('the setting', () {
    test('is off by default', () async {
      expect(await repository.watchEnabled().first, isFalse);
    });

    test('is kept on the phone and followed', () async {
      final values = StreamIterator<bool>(repository.watchEnabled());
      await values.moveNext();

      await repository.setEnabled(enabled: true);
      await values.moveNext();

      expect(values.current, isTrue);
      expect(await db.preference('biometrics_enabled'), 'true');
      await values.cancel();
    });

    test('goes with the session: signing out turns it off', () async {
      await repository.setEnabled(enabled: true);

      await db.clear();

      expect(await repository.watchEnabled().first, isFalse);
    });
  });

  group('confirming', () {
    test('asks for the fingerprint / face only, and says if it was', () async {
      prompt(reason: 'Confirm');

      expect(await repository.confirm('Confirm'), isTrue);
    });

    test('a cancelled or failed prompt is not a confirmation', () async {
      prompt(reason: 'Confirm', confirms: false);

      expect(await repository.confirm('Confirm'), isFalse);
    });

    test('an error (locked out, not set up) is not a confirmation', () async {
      when(
        () => auth.authenticate(
          localizedReason: any(named: 'localizedReason'),
          biometricOnly: true,
          persistAcrossBackgrounding: true,
        ),
      ).thenThrow(
        const LocalAuthException(code: LocalAuthExceptionCode.temporaryLockout),
      );

      expect(await repository.confirm('Confirm'), isFalse);
    });

    test('any other error from the phone is not a confirmation', () async {
      when(
        () => auth.authenticate(
          localizedReason: any(named: 'localizedReason'),
          biometricOnly: true,
          persistAcrossBackgrounding: true,
        ),
      ).thenThrow(PlatformException(code: 'channel-error'));
      when(auth.getAvailableBiometrics)
          .thenThrow(PlatformException(code: 'channel-error'));

      expect(await repository.confirm('Confirm'), isFalse);
      expect(await repository.isAvailable, isFalse);
    });
  });
}
