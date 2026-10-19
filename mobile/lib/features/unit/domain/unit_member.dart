import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/unit/domain/weekly_schedule.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'unit_member.freezed.dart';

/// Someone in the unit, as a primary member sees them in "Mi unidad".
@freezed
abstract class UnitMember with _$UnitMember {
  const factory UnitMember({
    required String membershipId,
    required String userId,
    required String fullName,

    /// E.164.
    required String phone,
    required MemberRole role,

    /// Only within [schedule]; otherwise at any time.
    required bool scheduled,
    required List<WeeklyWindow> schedule,
    required bool suspended,

    /// Suspended from the CMS: the app can't reactivate them.
    required bool suspendedByAdministration,
  }) = _UnitMember;

  const UnitMember._();

  /// Primaries are read-only in the app (only the CMS manages them).
  bool get manageable =>
      role == MemberRole.secondary || role == MemberRole.employee;
}
