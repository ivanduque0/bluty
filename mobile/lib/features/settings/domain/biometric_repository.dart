/// Asking for the fingerprint / Face ID before opening a gate: whether the
/// phone can, and whether the person wants it. The setting goes with the
/// session (signing out turns it off).
abstract interface class BiometricRepository {
  /// True when the phone has a fingerprint or a face set up for the app.
  Future<bool> get isAvailable;

  /// Off until turned on. Emits again whenever it changes.
  Stream<bool> watchEnabled();

  Future<void> setEnabled({required bool enabled});

  /// Shows the system prompt with [reason]; true only if the fingerprint /
  /// face matched (a cancel, a failure or a lockout is false).
  Future<bool> confirm(String reason);
}
