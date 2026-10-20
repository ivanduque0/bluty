import 'package:bluty/features/opening/domain/opening_membership.dart';

/// What the last sync left on the phone to open gates offline.
abstract interface class OpeningRepository {
  /// Every membership, in the API's order; empty before the first sync.
  Future<List<OpeningMembership>> memberships();
}
