import 'package:bluty/core/result.dart';
import 'package:bluty/features/sync/domain/sync_failure.dart';
import 'package:bluty/features/sync/domain/sync_validity.dart';

/// The permissions, schedules and controllers kept on the phone so gates open
/// without internet.
abstract interface class SyncRepository {
  /// Downloads them and replaces the stored ones, all or nothing. One at a
  /// time: a call while one is running gets that one's result.
  Future<Result<void, SyncFailure>> sync();

  /// Forgets them, secrets included (the session ended). Waits for a sync
  /// still running, so nothing is written after.
  Future<void> clear();

  /// The last sync's validity, or null if the app never synced.
  Future<SyncValidity?> validity();
}
