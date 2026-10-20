import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/domain/profile_repository.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:bluty/features/sync/presentation/sync_scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class _MockProfileRepository extends Mock implements ProfileRepository;

class _MockScheduler extends Mock implements SyncScheduler;

void main() {
  late _MockProfileRepository profiles;
  late StreamController<Profile?> stored;
  late _MockScheduler scheduler;

  setUp(() {
    profiles = _MockProfileRepository();
    scheduler = _MockScheduler();
    stored = StreamController<Profile?>();
    when(profiles.watchProfile).thenAnswer((_) => stored.stream);
    when(() => profiles.setActiveMembership(any())).thenAnswer((_) async {});
  });

  blocTest<ProfileCubit, ProfileState>(
    'shows the profile kept on the phone, and follows its changes',
    build: () => ProfileCubit(profiles, scheduler),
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
    build: () => ProfileCubit(profiles, scheduler),
    act: (cubit) {
      cubit.watch();
      stored.add(null);
    },
    expect: () => const [ProfileState.loading()],
  );

  blocTest<ProfileCubit, ProfileState>(
    'fails if the phone cannot read it, and can retry',
    build: () => ProfileCubit(profiles, scheduler),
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
    final cubit = ProfileCubit(profiles, scheduler);

    expect(await cubit.choose('m2'), isTrue);

    verify(() => profiles.setActiveMembership('m2')).called(1);
    await cubit.close();
  });

  test('says when the choice could not be kept', () async {
    when(() => profiles.setActiveMembership(any()))
        .thenThrow(StateError('disk'));
    final cubit = ProfileCubit(profiles, scheduler);

    expect(await cubit.choose('m2'), isFalse);
    verifyNever(scheduler.syncNow);
    await cubit.close();
  });

  test(
    'pulling to refresh waits for a sync, and says whether it updated',
    () async {
      final cubit = ProfileCubit(profiles, scheduler);

      when(scheduler.refresh).thenAnswer((_) async => true);
      expect(await cubit.refresh(), isTrue);
      when(scheduler.refresh).thenAnswer((_) async => false);
      expect(await cubit.refresh(), isFalse);

      verify(scheduler.refresh).called(2);
      await cubit.close();
    },
  );

  test('switching the contract syncs, to bring its data up to date', () async {
    final cubit = ProfileCubit(profiles, scheduler);

    await cubit.choose('m2');

    verify(scheduler.syncNow).called(1);
    await cubit.close();
  });
}
