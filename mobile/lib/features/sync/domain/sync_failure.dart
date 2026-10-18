/// Why a sync didn't happen. The data from the last one stays.
enum SyncFailure {
  /// No network: retried when it comes back.
  offline,

  /// The number is bound to another phone (DEVICE_MISMATCH): the app must
  /// sign out and wipe the local data.
  deviceMismatch,

  unknown,
}
