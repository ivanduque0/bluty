import 'package:freezed_annotation/freezed_annotation.dart';

part 'unit_access.freezed.dart';

enum AccessResult { granted, denied, failed, unknown }

enum AccessDirection { entry, exit }

enum AccessChannel { bluetooth, internet, unknown }

/// Why an opening was denied (by the backend's or the app's checks) or
/// failed.
enum AccessReason {
  gateNotInContract,
  membershipDeleted,
  membershipSuspended,
  membershipNotYetValid,
  membershipExpired,
  invalidChannel,
  serviceRestricted,
  gateRestricted,
  invalidRole,
  invalidScheduleMode,
  outsideSchedule,
  syncExpired,
  bluetoothFailed,
  controllerRejected,
  timeout,
  unknownTimeZone,
  notInSyncedData,
  missingKey,
  invalidKey,
  actuatorUnreachable,
  actuatorRejected,
}

/// One attempt to open a gate of the unit, as its log shows it.
@freezed
abstract class UnitAccess with _$UnitAccess {
  const factory UnitAccess({
    required String id,

    /// Who, as they were when it happened.
    required String personName,

    /// E.164.
    required String phone,
    required String gateName,

    /// Null for attempts recorded before the app sent it.
    required AccessDirection? direction,
    required AccessChannel channel,
    required AccessResult result,

    /// Null when granted, or for a reason this version doesn't know.
    required AccessReason? reason,
    required DateTime occurredAt,
  }) = _UnitAccess;
}

/// A page of the log, newest first.
@freezed
abstract class AccessPage with _$AccessPage {
  const factory AccessPage({
    required List<UnitAccess> items,

    /// For the next page; null on the last one.
    required String? nextCursor,
  }) = _AccessPage;
}

/// What the log is narrowed to. Dates are whole days, both included.
@freezed
abstract class AccessFilters with _$AccessFilters {
  const factory AccessFilters({
    DateTime? fromDay,
    DateTime? toDay,
    AccessDirection? direction,
    AccessResult? result,
    String? gateId,

    /// Name or phone; only sent from 2 characters.
    @Default('') String search,
  }) = _AccessFilters;

  const AccessFilters._();

  /// Set in the "Filtrar accesos" sheet (the search is apart).
  bool get narrowed =>
      fromDay != null ||
      toDay != null ||
      direction != null ||
      result != null ||
      gateId != null;
}
