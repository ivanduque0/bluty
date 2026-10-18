import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/domain/profile_repository.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class _MockProfileRepository extends Mock implements ProfileRepository;

void main() {
  late _MockProfileRepository profiles;
  late StreamController<Profile?> stored;

  setUp(() {
    profiles = _MockProfileRepository();
    stored = StreamController<Profile?>();
    when(profiles.watchProfile).thenAnswer((_) => stored.stream);
    when(() => profiles.setActiveMembership(any())).thenAnswer((_) async {});
  });

  blocTest<ProfileCubit, ProfileState>(
    'shows the profile kept on the phone, and follows its changes',
    build: () => ProfileCubit(profiles),
    act: (cubit) async {
      cubit.watch();
      stored.add(profile);
      await Future<void>.delayed(Duration.zero);
      stored.add(profile.copyWith(activeMembershipId: 'm1'));
    },
    expect: () => [
      const ProfileState.loading(),
      ProfileState.loaded(profile),
      ProfileState.loaded(profile.copyWith(activeMembershipId: 'm1')),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'waits for the first sync while there is nothing stored',
    build: () => ProfileCubit(profiles),
    act: (cubit) {
      cubit.watch();
      stored.add(null);
    },
    expect: () => const [ProfileState.loading()],
  );

  blocTest<ProfileCubit, ProfileState>(
    'fails if the phone cannot read it, and can retry',
    build: () => ProfileCubit(profiles),
    act: (cubit) async {
      cubit.watch();
      stored.addError(StateError('disk'));
      await Future<void>.delayed(Duration.zero);
      when(profiles.watchProfile).thenAnswer((_) => Stream.value(profile));
      cubit.watch();
    },
    expect: () => [
      const ProfileState.loading(),
      const ProfileState.failed(),
      const ProfileState.loading(),
      ProfileState.loaded(profile),
    ],
  );

  test('choosing a contract keeps it on the phone', () async {
    final cubit = ProfileCubit(profiles);

    expect(await cubit.choose('m2'), isTrue);

    verify(() => profiles.setActiveMembership('m2')).called(1);
    await cubit.close();
  });

  test('says when the choice could not be kept', () async {
    when(() => profiles.setActiveMembership(any()))
        .thenThrow(StateError('disk'));
    final cubit = ProfileCubit(profiles);

    expect(await cubit.choose('m2'), isFalse);
    await cubit.close();
  });
}
