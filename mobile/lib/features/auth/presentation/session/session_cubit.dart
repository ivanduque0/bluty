import 'dart:async';

import 'package:bluty/features/auth/domain/auth_repository.dart';
import 'package:bluty/features/auth/domain/signed_out_reason.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'session_cubit.freezed.dart';

/// Whether there is a session. The router follows it: no session, the login
/// screen.
@freezed
sealed class SessionState with _$SessionState {
  /// Reading the stored session at startup.
  const factory SessionState.unknown() = SessionUnknown;
  const factory SessionState.authenticated() = Authenticated;

  /// With why, so the login screen can explain it (e.g. the phone was
  /// released).
  const factory SessionState.unauthenticated({
    @Default(SignedOutReason.none) SignedOutReason reason,
  }) = Unauthenticated;
}

/// App-wide: one instance for the app's lifetime.
@lazySingleton
class SessionCubit extends Cubit<SessionState> {
  SessionCubit(this._auth) : super(const SessionState.unknown()) {
    // Ended by the server (renewal impossible) or by logging out.
    _signedOut = _auth.signedOut.listen(
      (reason) => emit(SessionState.unauthenticated(reason: reason)),
    );
  }

  final AuthRepository _auth;
  late final StreamSubscription<SignedOutReason> _signedOut;

  Future<void> restore() async => emit(
    await _auth.hasSession
        ? const SessionState.authenticated()
        : const SessionState.unauthenticated(),
  );

  void loggedIn() => emit(const SessionState.authenticated());

  Future<void> logout() => _auth.logout();

  @override
  Future<void> close() async {
    await _signedOut.cancel();
    await super.close();
  }
}
