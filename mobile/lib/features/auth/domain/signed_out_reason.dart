/// Why the app has no session.
enum SignedOutReason {
  /// Never logged in, or logged out from the app.
  none,

  /// The session expired or was revoked (e.g. a password-less login elsewhere).
  expired,

  /// The CMS released this phone, or the number is now bound to another one.
  deviceReleased,

  /// The person no longer belongs to any unit.
  notRegistered,
}
