import 'dart:async';

import 'package:bluty/core/result.dart';
import 'package:bluty/features/auth/domain/auth_repository.dart';
import 'package:bluty/features/auth/domain/signed_out_reason.dart';
import 'package:bluty/features/auth/presentation/session/session_cubit.dart';
import 'package:bluty/features/events/domain/event_queue.dart';
import 'package:bluty/features/sync/domain/sync_failure.dart';
import 'package:bluty/features/sync/domain/sync_repository.dart';
import 'package:bluty/features/sync/presentation/sync_scheduler.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart';

class _MockAuth extends Mock implements AuthRepository;

class _MockSync extends Mock implements SyncRepository;

class _MockConnectivity extends Mock implements Connectivity;

class _MockEvents extends Mock implements EventQueue;

void main() {
  late _MockAuth auth;
  late _MockSync sync;
  late _MockConnectivity connectivity;
  late StreamController<SignedOutReason> signedOut;
  late StreamController<List<ConnectivityResult>> network;
  late SessionCubit session;
  late Talker talker;
  late _MockEvents events;
  late SyncScheduler scheduler;

  setUpAll(() => registerFallbackValue(SignedOutReason.none));

  setUp(() {
    auth = _MockAuth();
    sync = _MockSync();
    connectivity = _MockConnectivity();
    signedOut = StreamController<SignedOutReason>.broadcast();
    network = StreamController<List<ConnectivityResult>>.broadcast();
    when(() => auth.signedOut).thenAnswer((_) => signedOut.stream);
    when(() => auth.signOut(any())).thenAnswer((_) async {});
    when(sync.sync).thenAnswer((_) async => const Result.ok(null));
    when(sync.clear).thenAnswer((_) async {});
    when(() => connectivity.onConnectivityChanged)
        .thenAnswer((_) => network.stream);
    when(connectivity.checkConnectivity)
        .thenAnswer((_) async => [ConnectivityResult.wifi]);
    session = SessionCubit(auth);
    talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    events = _MockEvents();
    when(events.upload).thenAnswer((_) async {});
    scheduler = SyncScheduler(
      sync,
      auth,
      session,
      connectivity,
      talker,
      events,
    );
  });

  tearDown(() async {
    await scheduler.dispose();
    await session.close();
    await signedOut.close();
    await network.close();
  });

  Future<void> signedIn() async {
    when(() => auth.hasSession).thenAnswer((_) async => true);
    await session.restore();
  }

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  group('syncs', () {
    test('when the app starts with a session', () async {
      await signedIn();

      scheduler.start();
      await settle();

      verify(sync.sync).called(1);
    });

    test('when the person logs in', () async {
      when(() => auth.hasSession).thenAnswer((_) async => false);
      await session.restore();
      scheduler.start();
      await settle();

      session.loggedIn();
      await settle();

      verify(sync.sync).called(1);
    });

    test('when the app comes back to the foreground', () async {
      await signedIn();
      scheduler.start();
      await settle();
      clearInteractions(sync);

      scheduler.appResumed();
      await settle();

      verify(sync.sync).called(1);
    });

    test('when the network comes back', () async {
      await signedIn();
      scheduler.start();
      await settle();
      network.add([ConnectivityResult.none]);
      await settle();
      clearInteractions(sync);

      network.add([ConnectivityResult.wifi]);
      await settle();

      verify(sync.sync).called(1);
    });
  });

  group('uploads the access log', () {
    test('as the session starts', () async {
      await signedIn();

      scheduler.start();
      await settle();

      verify(events.upload).called(1);
    });

    test('when the app comes back to the foreground', () async {
      await signedIn();
      scheduler.start();
      await settle();
      clearInteractions(events);

      scheduler.appResumed();
      await settle();

      verify(events.upload).called(1);
    });

    test('when the network comes back', () async {
      await signedIn();
      scheduler.start();
      await settle();
      network.add([ConnectivityResult.none]);
      await settle();
      clearInteractions(events);

      network.add([ConnectivityResult.wifi]);
      await settle();

      verify(events.upload).called(1);
    });

    test('after the sync, which brings who is logged in (a first login has '
        'nobody before it)', () async {
      final synced = Completer<Result<void, SyncFailure>>();
      when(sync.sync).thenAnswer((_) => synced.future);
      await signedIn();
      scheduler.start();
      await settle();

      verifyNever(events.upload);

      synced.complete(const Result.ok(null));
      await settle();

      verify(events.upload).called(1);
    });

    test('even when the sync fails', () async {
      when(sync.sync)
          .thenAnswer((_) async => const Result.failure(SyncFailure.offline));
      await signedIn();

      scheduler.start();
      await settle();

      verify(events.upload).called(1);
    });

    test('not if the sync signed the person out', () async {
      when(sync.sync).thenAnswer(
        (_) async => const Result.failure(SyncFailure.deviceMismatch),
      );
      when(() => auth.signOut(any())).thenAnswer((_) async {
        signedOut.add(SignedOutReason.deviceReleased);
      });
      await signedIn();

      scheduler.start();
      await settle();

      verifyNever(events.upload);
    });

    test('never without a session', () async {
      when(() => auth.hasSession).thenAnswer((_) async => false);
      await session.restore();
      scheduler.start();
      await settle();

      scheduler.appResumed();
      network
        ..add([ConnectivityResult.none])
        ..add([ConnectivityResult.wifi]);
      await settle();

      verifyNever(events.upload);
    });
  });

  test('when the app started offline and the network comes back, even if '
      'the platform only reports changes', () async {
    when(connectivity.checkConnectivity)
        .thenAnswer((_) async => [ConnectivityResult.none]);
    await signedIn();
    scheduler.start();
    await settle();
    clearInteractions(sync);

    network.add([ConnectivityResult.mobile]);
    await settle();

    verify(sync.sync).called(1);
  });

  test('a late answer about the network does not override a report that '
      'came first', () async {
    final check = Completer<List<ConnectivityResult>>();
    when(connectivity.checkConnectivity).thenAnswer((_) => check.future);
    await signedIn();
    scheduler.start();
    await settle();
    network.add([ConnectivityResult.none]);
    await settle();
    check.complete([ConnectivityResult.wifi]);
    await settle();
    clearInteractions(sync);

    network.add([ConnectivityResult.wifi]);
    await settle();

    verify(sync.sync).called(1);
  });

  test('when asked (opening My unit, switching contract)', () async {
    await signedIn();
    scheduler.start();
    await settle();
    clearInteractions(sync);

    scheduler.syncNow();
    await settle();

    verify(sync.sync).called(1);
  });

  test('pulling to refresh syncs, and tells when it is done', () async {
    final done = Completer<Result<void, SyncFailure>>();
    when(sync.sync).thenAnswer((_) => done.future);
    await signedIn();
    scheduler.start();
    await settle();
    var refreshed = false;

    unawaited(scheduler.refresh().then((_) => refreshed = true));
    await settle();
    expect(refreshed, isFalse);
    done.complete(const Result.ok(null));
    await settle();

    expect(refreshed, isTrue);
  });

  test('pulling to refresh without a session does nothing', () async {
    when(() => auth.hasSession).thenAnswer((_) async => false);
    await session.restore();
    scheduler.start();
    await settle();

    expect(await scheduler.refresh(), isFalse);

    verifyNever(sync.sync);
  });

  test(
    'refreshing says whether the data was updated ("Actualizar ahora")',
    () async {
      await signedIn();
      scheduler.start();
      await settle();

      when(sync.sync).thenAnswer((_) async => const Result.ok(null));
      expect(await scheduler.refresh(), isTrue);

      when(sync.sync)
          .thenAnswer((_) async => const Result.failure(SyncFailure.offline));
      expect(await scheduler.refresh(), isFalse);

      when(sync.sync).thenThrow(StateError('boom'));
      expect(await scheduler.refresh(), isFalse);
    },
  );

  group('does not sync', () {
    test('without a session', () async {
      when(() => auth.hasSession).thenAnswer((_) async => false);
      await session.restore();
      scheduler.start();
      await settle();

      scheduler
        ..appResumed()
        ..syncNow();
      network
        ..add([ConnectivityResult.none])
        ..add([ConnectivityResult.mobile]);
      await settle();

      verifyNever(sync.sync);
    });

    test('when the network was already there', () async {
      await signedIn();
      scheduler.start();
      await settle();
      clearInteractions(sync);

      // The first report is how things are, not a change.
      network.add([ConnectivityResult.wifi]);
      await settle();
      network.add([ConnectivityResult.mobile, ConnectivityResult.wifi]);
      await settle();

      verifyNever(sync.sync);
    });
  });

  group('wipes the local data', () {
    test('when the person logs out or is signed out', () async {
      await signedIn();
      scheduler.start();
      await settle();

      signedOut.add(SignedOutReason.expired);
      await settle();

      verify(sync.clear).called(1);
    });

    test('when the app starts without a session', () async {
      when(() => auth.hasSession).thenAnswer((_) async => false);
      await session.restore();

      scheduler.start();
      await settle();

      verify(sync.clear).called(1);
      verifyNever(sync.sync);
    });
  });

  test('signs out when the number is bound to another phone', () async {
    when(
      sync.sync,
    ).thenAnswer((_) async => const Result.failure(SyncFailure.deviceMismatch));
    await signedIn();

    scheduler.start();
    await settle();

    verify(() => auth.signOut(SignedOutReason.deviceReleased)).called(1);
  });

  test('a mismatch from an earlier session does not sign out the new one '
      '(logged out and in during the sync)', () async {
    final oldAnswer = Completer<Result<void, SyncFailure>>();
    var calls = 0;
    when(sync.sync).thenAnswer(
      (_) => ++calls == 1
          ? oldAnswer.future
          : Future.value(const Result<void, SyncFailure>.ok(null)),
    );
    await signedIn();
    scheduler.start();
    await settle();

    signedOut.add(SignedOutReason.none);
    await settle();
    session.loggedIn();
    await settle();
    oldAnswer.complete(const Result.failure(SyncFailure.deviceMismatch));
    await settle();

    verifyNever(() => auth.signOut(any()));
  });

  test('an error while wiping is logged, not left uncaught', () async {
    when(sync.clear).thenThrow(StateError('keystore'));
    when(() => auth.hasSession).thenAnswer((_) async => false);
    await session.restore();

    scheduler.start();
    await settle();

    expect(talker.history, isNotEmpty);
  });

  test('other failures keep the session and the data', () async {
    when(sync.sync)
        .thenAnswer((_) async => const Result.failure(SyncFailure.offline));
    await signedIn();

    scheduler.start();
    await settle();

    verifyNever(() => auth.signOut(any()));
    verifyNever(sync.clear);
  });
}
