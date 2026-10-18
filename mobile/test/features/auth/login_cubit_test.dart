import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/core/result.dart';
import 'package:bluty/features/auth/domain/auth_failure.dart';
import 'package:bluty/features/auth/domain/auth_repository.dart';
import 'package:bluty/features/auth/presentation/login/login_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late _MockAuthRepository auth;

  setUp(() => auth = _MockAuthRepository());

  blocTest<LoginCubit, LoginState>(
    'logs in',
    setUp: () =>
        when(() => auth.login(any()))
            .thenAnswer((_) async => const Result.ok(null)),
    build: () => LoginCubit(auth),
    act: (cubit) => cubit.submit('+584121234567'),
    expect: () => const [LoginState.submitting(), LoginState.succeeded()],
  );

  blocTest<LoginCubit, LoginState>(
    'shows why the login failed',
    setUp: () => when(
      () => auth.login(any()),
    ).thenAnswer((_) async => const Result.failure(AuthFailure.deviceMismatch)),
    build: () => LoginCubit(auth),
    act: (cubit) => cubit.submit('+584121234567'),
    expect: () => const [
      LoginState.submitting(),
      LoginState.failed(AuthFailure.deviceMismatch),
    ],
  );

  blocTest<LoginCubit, LoginState>(
    'rejects an empty phone without calling the API',
    build: () => LoginCubit(auth),
    act: (cubit) => cubit.submit('   '),
    expect: () => const [LoginState.failed(AuthFailure.invalidPhone)],
    verify: (_) => verifyNever(() => auth.login(any())),
  );

  blocTest<LoginCubit, LoginState>(
    'ignores a second tap while the first is in progress',
    setUp: () =>
        when(() => auth.login(any()))
            .thenAnswer((_) async => const Result.ok(null)),
    build: () => LoginCubit(auth),
    act: (cubit) => Future.wait([
      cubit.submit('+584121234567'),
      cubit.submit('+584121234567'),
    ]),
    expect: () => const [LoginState.submitting(), LoginState.succeeded()],
    verify: (_) => verify(() => auth.login(any())).called(1),
  );
}
