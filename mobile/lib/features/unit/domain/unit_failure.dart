/// Why "Mi unidad" couldn't do something.
enum UnitFailure {
  /// No network: "Mi unidad" works online only.
  offline,

  /// The person is no longer an active primary of the unit.
  notAllowed,

  unknown,
}
