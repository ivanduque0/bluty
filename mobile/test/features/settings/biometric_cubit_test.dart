import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/features/settings/domain/biometric_repository.dart';
import 'package:bluty/features/settings/presentation/biometric_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart';

class _MockBiometrics extends Mock implements BiometricRepository;

void main() {
  late _MockBiometrics biometrics;
  late StreamController<bool> enabled;
  late Talker talker;

  setUp(() {
    biometrics = _MockBiometrics();
    talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    enabled = StreamController<bool>();
    when(() => biometrics.isAvailable).thenAnswer((_) async => true);
    when(biometrics.watchEnabled).thenAnswer((_) => enabled.stream);
    when(() => biometrics.setEnabled(enabled: any(named: 'enabled')))
        .thenAnswer((invocation) async {
          enabled.add(invocation.namedArguments[#enabled] as bool);
        });
  });

  blocTest<BiometricCubit, BiometricState>(
    'tells whether it can be used and whether it is on',
    build: () => BiometricCubit(biometrics, talker),
    act: (cubit) async {
      await cubit.load();
      enabled.add(false);
    },
    expect: () => const [BiometricState(available: true, loaded: true)],
  );

  blocTest<BiometricCubit, BiometricState>(
    'turns on only once the fingerprint / face confirms it',
    setUp: () =>
        when(() => biometrics.confirm(any())).thenAnswer((_) async => true),
    build: () => BiometricCubit(biometrics, talker),
    act: (cubit) async {
      await cubit.load();
      enabled.add(false);
      await Future<void>.delayed(Duration.zero);
      await cubit.toggle('Confirm');
    },
    skip: 1,
    expect: () => const [
      BiometricState(available: true, enabled: true, loaded: true),
    ],
    verify: (_) {
      verify(() => biometrics.confirm('Confirm')).called(1);
      verify(() => biometrics.setEnabled(enabled: true)).called(1);
    },
  );

  blocTest<BiometricCubit, BiometricState>(
    'turning it off also asks first',
    setUp: () =>
        when(() => biometrics.confirm(any())).thenAnswer((_) async => true),
    build: () => BiometricCubit(biometrics, talker),
    act: (cubit) async {
      await cubit.load();
      enabled.add(true);
      await Future<void>.delayed(Duration.zero);
      await cubit.toggle('Confirm');
    },
    verify: (_) {
      verify(() => biometrics.confirm('Confirm')).called(1);
      verify(() => biometrics.setEnabled(enabled: false)).called(1);
    },
  );

  blocTest<BiometricCubit, BiometricState>(
    'stays as it was if not confirmed',
    setUp: () =>
        when(() => biometrics.confirm(any())).thenAnswer((_) async => false),
    build: () => BiometricCubit(biometrics, talker),
    act: (cubit) async {
      await cubit.load();
      enabled.add(false);
      await Future<void>.delayed(Duration.zero);
      await cubit.toggle('Confirm');
    },
    verify: (_) {
      verifyNever(() => biometrics.setEnabled(enabled: any(named: 'enabled')));
    },
  );

  test('closing it while it still loads is fine', () async {
    final available = Completer<bool>();
    when(() => biometrics.isAvailable).thenAnswer((_) => available.future);
    final cubit = BiometricCubit(biometrics, talker);

    final loading = cubit.load();
    await cubit.close();
    available.complete(true);
    await loading;
    enabled.add(true);
    await Future<void>.delayed(Duration.zero);

    expect(enabled.hasListener, isFalse);
  });

  blocTest<BiometricCubit, BiometricState>(
    'can still be turned off on a phone that lost its fingerprint / face, '
    'without asking (it no longer can)',
    setUp: () =>
        when(() => biometrics.isAvailable).thenAnswer((_) async => false),
    build: () => BiometricCubit(biometrics, talker),
    act: (cubit) async {
      await cubit.load();
      enabled.add(true);
      await Future<void>.delayed(Duration.zero);
      await cubit.toggle('Confirm');
    },
    verify: (_) {
      verifyNever(() => biometrics.confirm(any()));
      verify(() => biometrics.setEnabled(enabled: false)).called(1);
    },
  );

  blocTest<BiometricCubit, BiometricState>(
    'reads again whether it can be used (a fingerprint set up meanwhile)',
    build: () => BiometricCubit(biometrics, talker),
    act: (cubit) async {
      when(() => biometrics.isAvailable).thenAnswer((_) async => false);
      await cubit.load();
      enabled.add(false);
      await Future<void>.delayed(Duration.zero);
      when(() => biometrics.isAvailable).thenAnswer((_) async => true);
      await cubit.refreshAvailability();
    },
    expect: () => const [
      BiometricState(loaded: true),
      BiometricState(available: true, loaded: true),
    ],
  );

  test('a setting that cannot be saved is logged, not thrown', () async {
    when(() => biometrics.confirm(any())).thenAnswer((_) async => true);
    when(() => biometrics.setEnabled(enabled: any(named: 'enabled')))
        .thenThrow(StateError('disk'));
    final cubit = BiometricCubit(biometrics, talker);
    await cubit.load();
    enabled.add(false);
    await Future<void>.delayed(Duration.zero);

    await cubit.toggle('Confirm');

    expect(talker.history, isNotEmpty);
    await cubit.close();
  });

  test('a setting that cannot be read is logged, and shows as off', () async {
    final cubit = BiometricCubit(biometrics, talker);
    await cubit.load();

    enabled.addError(StateError('disk'));
    await Future<void>.delayed(Duration.zero);

    expect(talker.history, isNotEmpty);
    expect(cubit.state, const BiometricState(available: true, loaded: true));
    await cubit.close();
  });

  blocTest<BiometricCubit, BiometricState>(
    'cannot be turned on on a phone without fingerprint / face',
    setUp: () =>
        when(() => biometrics.isAvailable).thenAnswer((_) async => false),
    build: () => BiometricCubit(biometrics, talker),
    act: (cubit) async {
      await cubit.load();
      enabled.add(false);
      await Future<void>.delayed(Duration.zero);
      await cubit.toggle('Confirm');
    },
    verify: (_) {
      verifyNever(() => biometrics.confirm(any()));
      verifyNever(() => biometrics.setEnabled(enabled: any(named: 'enabled')));
    },
  );
}
