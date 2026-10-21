import 'dart:async';

import 'package:bluty/core/result.dart';
import 'package:bluty/features/auth/domain/auth_repository.dart';
import 'package:bluty/features/auth/domain/signed_out_reason.dart';
import 'package:bluty/features/auth/presentation/session/session_cubit.dart';
import 'package:bluty/features/events/domain/event_queue.dart';
import 'package:bluty/features/sync/domain/sync_failure.dart';
import 'package:bluty/features/sync/domain/sync_repository.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:injectable/injectable.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// When the app syncs: as the session starts (app start or login), when the
/// app comes back to the foreground and when the network comes back. When the
/// session ends, the local data goes with it. The access log waiting on the
/// phone is uploaded at those same moments.
@lazySingleton
class SyncScheduler {
  SyncScheduler(
    this._sync,
    this._auth,
    this._session,
    this._connectivity,
    this._talker,
    this._events,
  );

  final SyncRepository _sync;
  final AuthRepository _auth;
  final SessionCubit _session;
  final Connectivity _connectivity;
  final Talker _talker;
  final EventQueue _events;

  StreamSubscription<SessionState>? _sessionChanges;
  StreamSubscription<List<ConnectivityResult>>? _networkChanges;

  /// Null until known: asked at start, or else the first report (that one is
  /// how things are, not a change).
  bool? _online;

  /// Each session start or end is a new one: a sync's result only acts on
  /// the session it was started for.
  int _sessionGeneration = 0;

  /// Call once the stored session was read.
  void start() {
    _onSession(_session.state);
    _sessionChanges = _session.stream.listen(_onSession);
    _networkChanges = _connectivity.onConnectivityChanged.listen(_onNetwork);
    // Not every platform reports the current state on listening. A report
    // that arrives while asking is newer: the answer must not override it.
    _inBackground(() async {
      final online = _isOnline(await _connectivity.checkConnectivity());
      _online ??= online;
    });
  }

  void appResumed() {
    if (_signedIn) _syncAndUpload();
  }

  /// When a screen needs the data fresh (e.g. "Mi unidad", the contract's
  /// limits) or the person switched contract. Joins a sync already running.
  void syncNow() {
    if (_signedIn) _inBackground(_run);
  }

  /// Pull to refresh or "Actualizar ahora": a sync, done when it is. True if
  /// the data was updated; false if not (the screen then shows what's
  /// stored), never throws.
  Future<bool> refresh() async {
    if (!_signedIn) return false;
    try {
      return await _run();
      // Logged like the background ones; the gesture just ends.
      // ignore: avoid_catches_without_on_clauses
    } catch (error) {
      _talker.warning('Sync task failed (${error.runtimeType})');
      return false;
    }
  }

  Future<void> dispose() async {
    await _sessionChanges?.cancel();
    await _networkChanges?.cancel();
  }

  bool get _signedIn => _session.state is Authenticated;

  void _onSession(SessionState state) {
    _sessionGeneration++;
    switch (state) {
      case Authenticated():
        _syncAndUpload();
      // Also at startup: covers an app closed before a wipe finished.
      case Unauthenticated():
        _inBackground(_sync.clear);
      case SessionUnknown():
        break;
    }
  }

  void _onNetwork(List<ConnectivityResult> results) {
    final online = _isOnline(results);
    final cameBack = _online == false && online;
    _online = online;
    if (cameBack && _signedIn) _syncAndUpload();
  }

  /// The upload goes after the sync, whatever its result: the sync brings who
  /// is logged in, and a first login has nobody before it.
  void _syncAndUpload() => _inBackground(() async {
    final generation = _sessionGeneration;
    try {
      await _run();
    } finally {
      if (generation == _sessionGeneration && _signedIn) {
        await _events.upload();
      }
    }
  });

  static bool _isOnline(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);

  /// True if it synced.
  Future<bool> _run() async {
    final generation = _sessionGeneration;
    final result = await _sync.sync();
    final sameSession = generation == _sessionGeneration && _signedIn;
    if (result case Failure(failure: SyncFailure.deviceMismatch)
        when sameSession) {
      // This session is over now, before the sign-out reaches [_session].
      _sessionGeneration++;
      await _auth.signOut(SignedOutReason.deviceReleased);
    }
    return result is Ok;
  }

  /// Nobody waits for these: an error is logged (its type only, as it may
  /// quote stored data), never left uncaught.
  void _inBackground(Future<void> Function() task) => unawaited(
    Future<void>.sync(task).catchError((Object error) {
      _talker.warning('Sync task failed (${error.runtimeType})');
    }),
  );
}
