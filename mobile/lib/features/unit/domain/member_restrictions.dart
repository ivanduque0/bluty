import 'package:bluty/features/home/domain/profile.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'member_restrictions.freezed.dart';

/// Who set a restriction: the administration's can't be lifted from the app.
enum RestrictedBy { administration, primary }

/// What a member can't open, set on them alone (not on the unit or contract).
@freezed
abstract class MemberRestrictions with _$MemberRestrictions {
  const factory MemberRestrictions({
    /// Restricted gates, by gate id.
    @Default(<String, RestrictedBy>{}) Map<String, RestrictedBy> gates,

    /// Restricted ways of opening (Bluetooth, internet).
    @Default(<OpeningService, RestrictedBy>{})
    Map<OpeningService, RestrictedBy> services,
  }) = _MemberRestrictions;
}
