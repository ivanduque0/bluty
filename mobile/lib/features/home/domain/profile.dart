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

    /// The phone the account is bound to, once a sync brought it.
    BoundDevice? device,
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

  /// "María" for "María Pérez Gómez": how the home greets them.
  String get firstName => fullName.trim().split(RegExp(r'\s+')).first;

  String get displayPhone => formatPhone(phone);

  String get initials => initialsOf(fullName);
}

/// "+58 412 123 4567" for "+584121234567": Venezuelan numbers grouped as
/// people write them; any other one as stored (E.164).
String formatPhone(String phone) {
  final venezuelan = RegExp(r'^\+58(\d{3})(\d{3})(\d{4})$').firstMatch(phone);
  if (venezuelan == null) return phone;
  return '+58 ${venezuelan[1]} ${venezuelan[2]} ${venezuelan[3]}';
}

/// "MP" for "María Pérez Gómez": an avatar's letters.
String initialsOf(String fullName) => fullName
    .trim()
    .split(RegExp(r'\s+'))
    .where((name) => name.isNotEmpty)
    .take(2)
    .map((name) => String.fromCharCode(name.runes.first))
    .join()
    .toUpperCase();

/// The phone the account is bound to (ADR-0007): only it can log in.
@freezed
abstract class BoundDevice with _$BoundDevice {
  const factory BoundDevice({
    /// E.g. "Pixel 8"; null when the phone didn't say.
    required String? name,
    required DateTime boundAt,
  }) = _BoundDevice;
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

    /// How many members of each role the unit may have; null until a sync
    /// brings them.
    MemberLimits? limits,

    /// Every gate of the contract, by name, whether this member may open it
    /// or not.
    @Default(<ContractGate>[]) List<ContractGate> gates,

    /// Ways of opening restricted for the whole unit or contract, so for
    /// everyone in the unit.
    @Default(<OpeningService>{}) Set<OpeningService> servicesRestrictedForUnit,
  }) = _Membership;
}

/// A way of opening a gate, each one allowed or restricted on its own.
enum OpeningService { bluetooth, internet }

/// A gate of a contract.
@freezed
abstract class ContractGate with _$ContractGate {
  const factory ContractGate({
    required String id,
    required String name,

    /// Restricted for the whole unit or contract (only the administration
    /// sets those), so for everyone in the unit.
    @Default(false) bool restrictedForUnit,
  }) = _ContractGate;
}

/// The contract's limits per role in a unit. Suspended members count; removing
/// one frees the slot.
@freezed
abstract class MemberLimits with _$MemberLimits {
  const factory MemberLimits({
    required int primary,
    required int secondary,
    required int employee,
  }) = _MemberLimits;
}
