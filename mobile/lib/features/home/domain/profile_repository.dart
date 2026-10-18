import 'package:bluty/features/home/domain/profile.dart';

/// The profile kept on the phone by the sync.
abstract interface class ProfileRepository {
  /// Who is logged in and their units, as last synced: null until the first
  /// sync lands. Emits again whenever they change.
  Stream<Profile?> watchProfile();

  /// The contract Inicio shows; kept on this phone until signing out.
  Future<void> setActiveMembership(String membershipId);
}
