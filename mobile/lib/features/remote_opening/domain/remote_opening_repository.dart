import 'package:bluty/core/result.dart';
import 'package:bluty/features/remote_opening/domain/remote_opening.dart';

/// Opening a gate over the internet: the backend checks the rules and asks
/// the gate's controller (ADR-0015). It records every attempt itself.
abstract interface class RemoteOpeningRepository {
  /// Waits for the controller's answer (up to the server's 15 s). Safe to
  /// call again with the same command: no second opening is sent.
  Future<Result<RemoteOpeningOutcome, RemoteOpeningFailure>> open(
    RemoteOpeningCommand command,
  );
}
