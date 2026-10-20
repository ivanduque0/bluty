import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/features/opening/data/fake_bluetooth_gateway.dart';
import 'package:bluty/features/opening/domain/bluetooth_gateway.dart';
import 'package:bluty/features/opening/presentation/bluetooth_readiness_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeBluetoothGateway bluetooth;

  setUp(() => bluetooth = FakeBluetoothGateway());

  BluetoothReadinessCubit build() => BluetoothReadinessCubit(bluetooth);

  blocTest<BluetoothReadinessCubit, BluetoothReadinessState>(
    'tells how the Bluetooth is',
    setUp: () => bluetooth.radioState = RadioState.off,
    build: build,
    act: (cubit) => cubit.check(),
    expect: () => [const BluetoothReadinessState(radio: RadioState.off)],
  );

  group('"Activar Bluetooth"', () {
    blocTest<BluetoothReadinessCubit, BluetoothReadinessState>(
      'without the permission, asks for it',
      setUp: () => bluetooth.radioState = RadioState.denied,
      build: build,
      seed: () => const BluetoothReadinessState(radio: RadioState.denied),
      act: (cubit) => cubit.fix(),
      expect: () => [
        const BluetoothReadinessState(radio: RadioState.denied, busy: true),
        const BluetoothReadinessState(radio: RadioState.ready),
      ],
      verify: (_) => expect(bluetooth.settingsOpened, 0),
    );

    blocTest<BluetoothReadinessCubit, BluetoothReadinessState>(
      'a first "no" stays here; a second one opens the phone settings',
      setUp: () => bluetooth
        ..radioState = RadioState.denied
        ..grantsPermission = false,
      build: build,
      seed: () => const BluetoothReadinessState(radio: RadioState.denied),
      act: (cubit) async {
        await cubit.fix();
        expect(bluetooth.settingsOpened, 0);
        await cubit.fix();
      },
      verify: (cubit) {
        expect(bluetooth.settingsOpened, 1);
        expect(cubit.state.radio, RadioState.denied);
      },
    );

    blocTest<BluetoothReadinessCubit, BluetoothReadinessState>(
      'turned off: asks the system to turn it on (Android)',
      setUp: () => bluetooth.radioState = RadioState.off,
      build: build,
      seed: () => const BluetoothReadinessState(radio: RadioState.off),
      act: (cubit) => cubit.fix(),
      skip: 1,
      expect: () => [const BluetoothReadinessState(radio: RadioState.ready)],
    );

    blocTest<BluetoothReadinessCubit, BluetoothReadinessState>(
      "where the system can't (iOS), opens the settings",
      setUp: () => bluetooth
        ..radioState = RadioState.off
        ..turnsOn = false,
      build: build,
      seed: () => const BluetoothReadinessState(radio: RadioState.off),
      act: (cubit) => cubit.fix(),
      skip: 1,
      expect: () => [const BluetoothReadinessState(radio: RadioState.off)],
      verify: (_) => expect(bluetooth.settingsOpened, 1),
    );

    blocTest<BluetoothReadinessCubit, BluetoothReadinessState>(
      'not known yet (iOS at first): asking for the permission tells',
      setUp: () => bluetooth.radioState = RadioState.unknown,
      build: build,
      seed: () => const BluetoothReadinessState(radio: RadioState.unknown),
      act: (cubit) {
        bluetooth.radioState = RadioState.denied;
        return cubit.fix();
      },
      skip: 1,
      expect: () => [const BluetoothReadinessState(radio: RadioState.ready)],
    );

    blocTest<BluetoothReadinessCubit, BluetoothReadinessState>(
      'without Bluetooth LE there is nothing to do',
      setUp: () => bluetooth.radioState = RadioState.unsupported,
      build: build,
      seed: () => const BluetoothReadinessState(radio: RadioState.unsupported),
      act: (cubit) => cubit.fix(),
      expect: () => <BluetoothReadinessState>[],
    );
  });
}
