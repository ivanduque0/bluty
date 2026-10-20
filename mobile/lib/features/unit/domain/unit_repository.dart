import 'package:bluty/core/result.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/unit/domain/add_member_failure.dart';
import 'package:bluty/features/unit/domain/edit_member_failure.dart';
import 'package:bluty/features/unit/domain/member_restrictions.dart';
import 'package:bluty/features/unit/domain/phone_lookup.dart';
import 'package:bluty/features/unit/domain/unit_access.dart';
import 'package:bluty/features/unit/domain/unit_failure.dart';
import 'package:bluty/features/unit/domain/unit_member.dart';
import 'package:bluty/features/unit/domain/weekly_schedule.dart';

/// A unit as its primary members manage it, straight from the backend.
abstract interface class UnitRepository {
  /// Everyone in the unit (primaries included, read-only), ordered by name.
  Future<Result<List<UnitMember>, UnitFailure>> members({
    required String contractId,
    required String unitId,
  });

  /// Whether [phone] (E.164) already uses Bluty, and is already in the unit.
  /// Limited to a few look-ups an hour.
  Future<Result<PhoneLookup, AddMemberFailure>> lookUp({
    required String contractId,
    required String unitId,
    required String phone,
  });

  /// Adds [phone] as a secondary member or an employee. [fullName] only for
  /// a phone without an account; an empty [schedule] means at any time.
  Future<Result<void, AddMemberFailure>> addMember({
    required String contractId,
    required String unitId,
    required String phone,
    required MemberRole role,
    required List<WeeklyWindow> schedule,
    String? fullName,
  });

  /// Changes a member's [role] or [schedule] (an empty one means at any
  /// time); what isn't given stays as the backend has it now.
  Future<Result<UnitMember, EditMemberFailure>> updateMember({
    required String contractId,
    required String unitId,
    required String membershipId,
    MemberRole? role,
    List<WeeklyWindow>? schedule,
  });

  Future<Result<UnitMember, EditMemberFailure>> setSuspended({
    required String contractId,
    required String unitId,
    required String membershipId,
    required bool suspended,
  });

  Future<Result<void, EditMemberFailure>> removeMember({
    required String contractId,
    required String unitId,
    required String membershipId,
  });

  /// The member's own restrictions.
  Future<Result<MemberRestrictions, EditMemberFailure>> restrictions({
    required String contractId,
    required String unitId,
    required String membershipId,
  });

  Future<Result<void, EditMemberFailure>> setGateAllowed({
    required String contractId,
    required String unitId,
    required String membershipId,
    required String gateId,
    required bool allowed,
  });

  /// A page of the unit's access log (everyone's attempts), newest first:
  /// the first one without [cursor], then each page's `nextCursor`.
  Future<Result<AccessPage, UnitFailure>> accesses({
    required String contractId,
    required String unitId,
    AccessFilters filters,
    String? cursor,
  });

  /// Opening over Bluetooth or over the internet, each on its own.
  Future<Result<void, EditMemberFailure>> setServiceAllowed({
    required String contractId,
    required String unitId,
    required String membershipId,
    required OpeningService service,
    required bool allowed,
  });
}
