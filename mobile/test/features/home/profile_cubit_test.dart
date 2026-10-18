import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/core/result.dart';
import 'package:bluty/features/auth/domain/auth_failure.dart';
import 'package:bluty/features/home/domain/profile_repository.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class _MockProfileRepository extends Mock implements ProfileRepository;

void main() {
  late _MockProfileRepository profiles;

  setUp(() => profiles = _MockProfileRepository());

  blocTest<ProfileCubit, ProfileState>(
    'loads who is logged in and their units',
    setUp: () =>
        when(() => profiles.profile())
            .thenAnswer((_) async => const Result.ok(profile)),
    build: () => ProfileCubit(profiles),
    act: (cubit) => cubit.load(),
    expect: () => [
      const ProfileState.loading(),
      const ProfileState.loaded(profile),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'fails without network, and can retry',
    setUp: () =>
        when(() => profiles.profile())
            .thenAnswer((_) async => const Result.failure(AuthFailure.offline)),
    build: () => ProfileCubit(profiles),
    act: (cubit) => cubit.load(),
    expect: () => const [
      ProfileState.loading(),
      ProfileState.failed(AuthFailure.offline),
    ],
  );
}
