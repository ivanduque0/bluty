import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/features/auth/domain/auth_repository.dart';
import 'package:bluty/features/auth/domain/signed_out_reason.dart';
import 'package:bluty/features/auth/presentation/session/session_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late _MockAuthRepository auth;
  late StreamController<SignedOutReason> signedOut;

  setUp(() {
    auth = _MockAuthRepository();
    signedOut = StreamController<SignedOutReason>.broadcast();
    when(() => auth.signedOut).thenAnswer((_) => signedOut.stream);
  });

  tearDown(() => signedOut.close());

  blocTest<SessionCubit, SessionState>(
    'starts authenticated when a session is stored',
    setUp: () => when(() => auth.hasSession).thenAnswer((_) async => true),
    build: () => SessionCubit(auth),
    act: (cubit) => cubit.restore(),
    expect: () => const [SessionState.authenticated()],
  );

  blocTest<SessionCubit, SessionState>(
    'starts on the login screen without one',
    setUp: () => when(() => auth.hasSession).thenAnswer((_) async => false),
    build: () => SessionCubit(auth),
    act: (cubit) => cubit.restore(),
    expect: () => const [SessionState.unauthenticated()],
  );

  blocTest<SessionCubit, SessionState>(
    'follows the server ending the session, with why',
    build: () => SessionCubit(auth),
    seed: () => const SessionState.authenticated(),
    act: (_) => signedOut.add(SignedOutReason.deviceReleased),
    expect: () => const [
      SessionState.unauthenticated(reason: SignedOutReason.deviceReleased),
    ],
  );

  blocTest<SessionCubit, SessionState>(
    'is authenticated after logging in',
    build: () => SessionCubit(auth),
    act: (cubit) => cubit.loggedIn(),
    expect: () => const [SessionState.authenticated()],
  );
}
