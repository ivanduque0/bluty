import 'package:bluty/core/result.dart';
import 'package:bluty/features/sync/domain/sync_failure.dart';
import 'package:bluty/features/sync/domain/sync_validity.dart';

/// The permissions, schedules and controllers kept on the phone so gates open
/// without internet.
abstract interface class SyncRepository {
  /// Downloads them and replaces the stored ones, all or nothing.
  Future<Result<void, SyncFailure>> sync();

  /// The last sync's validity, or null if the app never synced.
  Future<SyncValidity?> validity();
}
