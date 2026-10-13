import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/core/result.dart';
import 'package:bluty/features/auth/data/auth_repository.dart';
import 'package:bluty/features/auth/domain/auth_failure.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late _MockAuthRepository auth;

  setUp(() => auth = _MockAuthRepository());

  blocTest<ProfileCubit, ProfileState>(
    'loads who is logged in and their units',
    setUp: () =>
        when(() => auth.profile()).thenAnswer((_) async => Result.ok(profile)),
    build: () => ProfileCubit(auth),
    act: (cubit) => cubit.load(),
    expect: () => [const ProfileState.loading(), ProfileState.loaded(profile)],
  );

  blocTest<ProfileCubit, ProfileState>(
    'fails without network, and can retry',
    setUp: () =>
        when(() => auth.profile())
            .thenAnswer((_) async => const Result.failure(AuthFailure.offline)),
    build: () => ProfileCubit(auth),
    act: (cubit) => cubit.load(),
    expect: () => const [
      ProfileState.loading(),
      ProfileState.failed(AuthFailure.offline),
    ],
  );
}
