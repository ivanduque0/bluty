import 'package:bluty/core/result.dart';
import 'package:bluty/features/auth/domain/auth_failure.dart';
import 'package:bluty/features/auth/domain/signed_out_reason.dart';

/// Logging in with a phone number from this device, and the session that
/// follows. The presentation layer only knows this interface.
abstract interface class AuthRepository {
  Future<bool> get hasSession;

  /// Emits whenever the session ends, with why.
  Stream<SignedOutReason> get signedOut;

  /// The first login binds this phone to the account; later ones only work
  /// from it. [phone] is in E.164 (`+584121234567`).
  Future<Result<void, AuthFailure>> login(String phone);

  /// Revokes the session on the server (best effort) and forgets it here. The
  /// phone stays bound to the account.
  Future<void> logout();

  /// Ends the session here only, telling the app why: the server already
  /// refused it (e.g. the number is bound to another phone).
  Future<void> signOut(SignedOutReason reason);
}
