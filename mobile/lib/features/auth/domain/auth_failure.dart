/// Why logging in, or loading the profile, didn't work.
enum AuthFailure {
  /// The number isn't a valid phone number.
  invalidPhone,

  /// The number has no access to any building.
  notRegistered,

  /// The number is bound to another phone; the administration must release it.
  deviceMismatch,

  /// Too many attempts: wait a minute.
  tooManyAttempts,

  /// No connection to the server.
  offline,

  /// Anything else the server said.
  unknown,
}
