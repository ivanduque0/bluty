import 'package:bluty/features/opening/domain/nearby_accesses.dart';
import 'package:bluty/features/opening/domain/opening_membership.dart';

/// What the last sync left on the phone to open gates offline.
abstract interface class OpeningRepository {
  /// Every membership, in the API's order; empty before the first sync.
  Future<List<OpeningMembership>> memberships();

  /// The controllers of the person's contracts, by id, each with its gates by
  /// id; empty before the first sync.
  Future<List<KnownController>> controllers();

  /// The key to sign commands to [controllerId] with (ADR-0011); null if the
  /// last sync didn't bring it.
  Future<String?> controllerSecret(String controllerId);
}
