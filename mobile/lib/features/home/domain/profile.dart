import 'package:bluty/features/sync/domain/sync_validity.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile.freezed.dart';

/// Who is logged in and the units they belong to, as last synced.
@freezed
abstract class Profile with _$Profile {
  const factory Profile({
    required ProfileUser user,
    required List<Membership> memberships,

    /// How long this data lets the app open gates without internet.
    required SyncValidity validity,

    /// The membership chosen on this phone, if any.
    String? activeMembershipId,
  }) = _Profile;

  const Profile._();

  /// The building being viewed: the one chosen on this phone or, if none was
  /// (or it's gone), the first one.
  Membership? get activeMembership =>
      memberships.where((m) => m.id == activeMembershipId).firstOrNull ??
      memberships.firstOrNull;
}

@freezed
abstract class ProfileUser with _$ProfileUser {
  const factory ProfileUser({
    required String id,
    required String fullName,
    required String phone,
  }) = _ProfileUser;

  const ProfileUser._();

  List<String> get _names => fullName.trim().split(RegExp(r'\s+'));

  /// "María" for "María Pérez Gómez": how the home greets them.
  String get firstName => _names.first;

  /// "MP" for "María Pérez Gómez": the avatar.
  String get initials => _names
      .take(2)
      .map((name) => String.fromCharCode(name.runes.first))
      .join()
      .toUpperCase();
}

/// The person's role in a unit.
enum MemberRole {
  primary,
  secondary,
  employee,

  /// A role newer than this version of the app.
  unknown,
}

/// Belonging to one unit of one contract (building).
@freezed
abstract class Membership with _$Membership {
  const factory Membership({
    required String id,
    required MemberRole role,
    required bool suspended,
    required String unitId,
    required String unitLabel,
    required String contractId,
    required String contractName,

    /// IANA zone the contract's schedules are written in.
    required String contractTimezone,
  }) = _Membership;
}
