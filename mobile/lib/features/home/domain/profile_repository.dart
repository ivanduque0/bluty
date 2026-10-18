import 'package:bluty/core/result.dart';
import 'package:bluty/features/auth/domain/auth_failure.dart';
import 'package:bluty/features/home/domain/profile.dart';

/// Where the logged-in profile comes from. Today the API; stage 2's sync
/// moves it to the local database without the screens noticing.
abstract interface class ProfileRepository {
  Future<Result<Profile, AuthFailure>> profile();
}
