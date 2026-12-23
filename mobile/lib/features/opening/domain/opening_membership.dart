import 'package:bluty/features/home/domain/profile.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'opening_membership.freezed.dart';

/// The widest level a restriction was set at (the backend's `restrictedAt`).
/// [unknown]: a level this version doesn't know.
enum RestrictionLevel { contract, unit, membership, unknown }

/// "Siempre" or "Por horario"; [unknown] for a mode this version doesn't know.
enum ScheduleMode { always, scheduled, unknown }

/// Who a gate is for. [unknown]: not synced yet, or one this version doesn't
/// know.
enum GateType { vehicle, pedestrian, unknown }

/// A weekly window in the contract's local time. `day` as `DateTime.monday`
/// … `DateTime.sunday`; minutes since midnight, `startMinute` included and
/// `endMinute` (up to 1440) excluded. Overnight ranges come as two windows.
@freezed
abstract class ScheduleRule with _$ScheduleRule {
  const factory ScheduleRule({
    required int day,
    required int startMinute,
    required int endMinute,
  }) = _ScheduleRule;
}

/// A gate of the contract and whether this membership may open it.
@freezed
abstract class GateAccess with _$GateAccess {
  const factory GateAccess({
    required String name,
    required bool allowed,
    @Default(GateType.unknown) GateType type,

    /// Set when not `allowed`.
    RestrictionLevel? restrictedAt,
  }) = _GateAccess;
}

/// A way of opening (Bluetooth, internet) and whether this membership may use
/// it.
@freezed
abstract class ServiceAccess with _$ServiceAccess {
  const factory ServiceAccess({
    required bool allowed,
    RestrictionLevel? restrictedAt,
  }) = _ServiceAccess;
}

/// What the app needs, from the last sync, to decide offline whether a
/// membership may open a gate (ADR-0004).
@freezed
abstract class OpeningMembership with _$OpeningMembership {
  const factory OpeningMembership({
    required String id,
    required String contractId,
    required String contractName,
    required String unitId,
    required String unitLabel,
    required MemberRole role,
    required bool suspended,
    required ScheduleMode scheduleMode,
    required List<ScheduleRule> schedule,

    /// IANA, e.g. "America/Caracas".
    required String timeZone,

    /// Every gate of the contract, by id.
    required Map<String, GateAccess> gates,
    required Map<OpeningService, ServiceAccess> services,
  }) = _OpeningMembership;
}
