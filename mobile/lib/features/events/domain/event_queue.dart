import 'package:bluty/features/events/domain/access_attempt.dart';

/// Every attempt to open, kept on the phone until the API has it (S6): nothing
/// is lost offline.
abstract interface class EventQueue {
  /// Keeps [attempt] for the person logged in. Never throws: one that can't
  /// be kept is logged.
  Future<void> record(AccessAttempt attempt);

  /// Sends what's waiting, in batches. Asked while sending, it sends again
  /// after (an attempt recorded meanwhile goes too). Never throws: what isn't
  /// sent waits for the next time.
  Future<void> upload();
}
