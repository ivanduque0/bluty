import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/core/result.dart';
import 'package:bluty/features/auth/domain/auth_repository.dart';
import 'package:bluty/features/auth/domain/signed_out_reason.dart';
import 'package:bluty/features/events/domain/event_queue.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/remote_opening/domain/remote_opening.dart';
import 'package:bluty/features/remote_opening/domain/remote_opening_repository.dart';
import 'package:bluty/features/remote_opening/presentation/remote_opening_cubit.dart';
import 'package:bluty/features/settings/domain/biometric_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements RemoteOpeningRepository;

class _MockBiometrics extends Mock implements BiometricRepository;

class _MockEvents extends Mock implements EventQueue;

class _MockAuth extends Mock implements AuthRepository;

const _request = RemoteOpeningRequest(
  gateId: 'g-car',
  gateName: 'Portón vehicular',
  membershipId: 'm1',
  contractName: 'Torres del Parque',
  direction: OpenDirection.entry,
);

const _anyCommand = RemoteOpeningCommand(
  gateId: 'g',
  membershipId: 'm',
  direction: OpenDirection.entry,
  eventId: 'e',
);

typedef _Answer = Result<RemoteOpeningOutcome, RemoteOpeningFailure>;

void main() {
  late _MockRemote remote;
  late _MockBiometrics biometrics;
  late _MockEvents events;
  late _MockAuth auth;

  /// Every command sent, in order.
  late List<RemoteOpeningCommand> sent;

  void answer(_Answer result) =>
      when(() => remote.open(any())).thenAnswer((invocation) async {
        sent.add(invocation.positionalArguments.single as RemoteOpeningCommand);
        return result;
      });

  setUpAll(() {
    registerFallbackValue(_anyCommand);
    registerFallbackValue(SignedOutReason.deviceReleased);
  });

  setUp(() {
    remote = _MockRemote();
    biometrics = _MockBiometrics();
    events = _MockEvents();
    auth = _MockAuth();
    sent = [];
    when(biometrics.watchEnabled).thenAnswer((_) => Stream.value(false));
    when(() => auth.signOut(any())).thenAnswer((_) async {});
    answer(const _Answer.ok(RemoteOpeningOutcome.opened()));
  });

  RemoteOpeningCubit build() => RemoteOpeningCubit(remote, biometrics, auth);

  Future<void> start(RemoteOpeningCubit cubit) =>
      cubit.start(_request, biometricReason: 'Confirm');

  blocTest<RemoteOpeningCubit, RemoteOpeningState>(
    'bound to another phone: signs out, as sync does, so the login says why',
    build: build,
    setUp: () =>
        answer(const _Answer.failure(RemoteOpeningFailure.deviceMismatch)),
    act: start,
    verify: (_) =>
        verify(() => auth.signOut(SignedOutReason.deviceReleased)).called(1),
  );

  blocTest<RemoteOpeningCubit, RemoteOpeningState>(
    'any other refusal keeps the session',
    build: build,
    setUp: () =>
        answer(const _Answer.failure(RemoteOpeningFailure.eventIdTaken)),
    act: start,
    verify: (_) => verifyNever(() => auth.signOut(any())),
  );

  blocTest<RemoteOpeningCubit, RemoteOpeningState>(
    'opened: the gate, the membership and the way chosen are sent',
    build: build,
    act: start,
    expect: () => [
      const RemoteOpeningState.checking(),
      const RemoteOpeningState.opening(),
      isA<RemoteOpeningOpened>(),
    ],
    verify: (_) {
      final command = sent.single;
      expect(command.gateId, 'g-car');
      expect(command.membershipId, 'm1');
      expect(command.direction, OpenDirection.entry);
      expect(command.eventId, matches(RegExp(r'^[0-9a-f-]{36}$')));
      verifyZeroInteractions(events);
    },
  );

  group('the fingerprint / Face ID', () {
    blocTest<RemoteOpeningCubit, RemoteOpeningState>(
      'on and confirmed: it opens',
      setUp: () {
        when(biometrics.watchEnabled).thenAnswer((_) => Stream.value(true));
        when(() => biometrics.confirm('Confirm')).thenAnswer((_) async => true);
      },
      build: build,
      act: start,
      expect: () => [
        const RemoteOpeningState.checking(),
        const RemoteOpeningState.opening(),
        isA<RemoteOpeningOpened>(),
      ],
    );

    blocTest<RemoteOpeningCubit, RemoteOpeningState>(
      'on and not confirmed: back, nothing sent',
      setUp: () {
        when(biometrics.watchEnabled).thenAnswer((_) => Stream.value(true));
        when(() => biometrics.confirm(any())).thenAnswer((_) async => false);
      },
      build: build,
      act: start,
      expect: () => [
        const RemoteOpeningState.checking(),
        const RemoteOpeningState.cancelled(),
      ],
      verify: (_) => expect(sent, isEmpty),
    );

    blocTest<RemoteOpeningCubit, RemoteOpeningState>(
      'off: never asked',
      build: build,
      act: start,
      verify: (_) => verifyNever(() => biometrics.confirm(any())),
    );
  });

  blocTest<RemoteOpeningCubit, RemoteOpeningState>(
    "denied, with the rule's reason",
    setUp: () => answer(
      const _Answer.ok(
        RemoteOpeningOutcome.denied(RemoteDenialReason.membershipExpired),
      ),
    ),
    build: build,
    act: start,
    skip: 2,
    expect: () => [
      const RemoteOpeningState.denied(RemoteDenialReason.membershipExpired),
    ],
  );

  for (final reason in RemoteFailureReason.values) {
    blocTest<RemoteOpeningCubit, RemoteOpeningState>(
      'failed: ${reason.name}',
      setUp: () => answer(_Answer.ok(RemoteOpeningOutcome.failed(reason))),
      build: build,
      act: start,
      skip: 2,
      expect: () => [RemoteOpeningState.failed(reason)],
    );
  }

  blocTest<RemoteOpeningCubit, RemoteOpeningState>(
    "a result this version doesn't know: failed for an unknown reason",
    setUp: () => answer(const _Answer.ok(RemoteOpeningOutcome.unknown())),
    build: build,
    act: start,
    skip: 2,
    expect: () => [
      const RemoteOpeningState.failed(RemoteFailureReason.unknown),
    ],
  );

  blocTest<RemoteOpeningCubit, RemoteOpeningState>(
    'offline: says so, nothing recorded on the phone',
    setUp: () => answer(const _Answer.failure(RemoteOpeningFailure.offline)),
    build: build,
    act: start,
    skip: 2,
    expect: () => [const RemoteOpeningState.offline()],
    verify: (_) => verifyZeroInteractions(events),
  );

  for (final failure in RemoteOpeningFailure.values.where(
    (f) => f != RemoteOpeningFailure.offline,
  )) {
    blocTest<RemoteOpeningCubit, RemoteOpeningState>(
      'request failed: ${failure.name}',
      setUp: () => answer(_Answer.failure(failure)),
      build: build,
      act: start,
      skip: 2,
      expect: () => [RemoteOpeningState.error(failure)],
    );
  }

  blocTest<RemoteOpeningCubit, RemoteOpeningState>(
    '"Retry" sends the same attempt again (same eventId), without asking '
    'for the fingerprint again',
    setUp: () {
      when(biometrics.watchEnabled).thenAnswer((_) => Stream.value(true));
      when(() => biometrics.confirm(any())).thenAnswer((_) async => true);
      answer(const _Answer.failure(RemoteOpeningFailure.offline));
    },
    build: build,
    act: (cubit) async {
      await start(cubit);
      answer(const _Answer.ok(RemoteOpeningOutcome.opened()));
      await cubit.retry();
    },
    skip: 3,
    expect: () => [
      const RemoteOpeningState.opening(),
      isA<RemoteOpeningOpened>(),
    ],
    verify: (_) {
      expect(sent, hasLength(2));
      expect(sent.last, sent.first);
      verify(() => biometrics.confirm(any())).called(1);
    },
  );

  blocTest<RemoteOpeningCubit, RemoteOpeningState>(
    'opening again is a new attempt: a new eventId, the fingerprint again',
    setUp: () {
      when(biometrics.watchEnabled).thenAnswer((_) => Stream.value(true));
      when(() => biometrics.confirm(any())).thenAnswer((_) async => true);
      answer(
        const _Answer.ok(
          RemoteOpeningOutcome.failed(RemoteFailureReason.controllerOffline),
        ),
      );
    },
    build: build,
    act: (cubit) async {
      await start(cubit);
      await cubit.openAgain();
    },
    verify: (_) {
      expect(sent, hasLength(2));
      expect(sent.last.eventId, isNot(sent.first.eventId));
      expect(sent.last.copyWith(eventId: ''), sent.first.copyWith(eventId: ''));
      verify(() => biometrics.confirm(any())).called(2);
      verifyZeroInteractions(events);
    },
  );
}
