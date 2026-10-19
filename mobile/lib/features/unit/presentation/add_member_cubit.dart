import 'package:bluty/core/result.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/sync/presentation/sync_scheduler.dart';
import 'package:bluty/features/unit/domain/add_member_failure.dart';
import 'package:bluty/features/unit/domain/phone_lookup.dart';
import 'package:bluty/features/unit/domain/unit_repository.dart';
import 'package:bluty/features/unit/domain/weekly_schedule.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'add_member_cubit.freezed.dart';

enum LookupStatus { idle, searching, found, failed }

@freezed
abstract class AddMemberState with _$AddMemberState {
  const factory AddMemberState({
    /// The phone looked up (E.164).
    String? phone,
    @Default(LookupStatus.idle) LookupStatus lookupStatus,
    PhoneLookup? lookup,
    @Default(MemberRole.secondary) MemberRole role,

    /// "Por horario"; otherwise "Siempre".
    @Default(false) bool scheduled,
    @Default(<WeeklyWindow>[]) List<WeeklyWindow> schedule,

    /// Only for a phone without an account.
    @Default('') String fullName,
    @Default(false) bool submitting,

    /// Why the look-up failed; kept apart from [failure] (adding), so
    /// choosing the rest doesn't hide it.
    AddMemberFailure? lookupFailure,

    /// Why adding failed.
    AddMemberFailure? failure,
    @Default(false) bool added,
  }) = _AddMemberState;

  const AddMemberState._();

  /// [slotsLeft] for the chosen role; null when the limits aren't known yet
  /// (the backend still checks).
  bool canSubmit({required int? slotsLeft}) {
    final lookup = this.lookup;
    return lookupStatus == LookupStatus.found &&
        lookup != null &&
        !lookup.alreadyInUnit &&
        (lookup.existingName != null || fullName.trim().length >= 2) &&
        (!scheduled || schedule.isNotEmpty) &&
        (slotsLeft == null || slotsLeft > 0) &&
        !submitting;
  }
}

/// "Agregar usuario": look the phone up, choose the role and when, add.
@injectable
class AddMemberCubit extends Cubit<AddMemberState> {
  AddMemberCubit(this._units, this._scheduler) : super(const AddMemberState());

  final UnitRepository _units;
  final SyncScheduler _scheduler;
  late String _contractId;
  late String _unitId;

  void start({required String contractId, required String unitId}) {
    _contractId = contractId;
    _unitId = unitId;
    // The contract's limits per role come with the sync: fresh before adding.
    _scheduler.syncNow();
  }

  /// [phone] in E.164. Looked up once (the backend allows a few an hour).
  Future<void> lookUp(String phone) async {
    if (phone == state.phone && state.lookupStatus != LookupStatus.failed) {
      return;
    }
    emit(
      AddMemberState(
        phone: phone,
        lookupStatus: LookupStatus.searching,
        role: state.role,
        scheduled: state.scheduled,
        schedule: state.schedule,
      ),
    );
    final result = await _units.lookUp(
      contractId: _contractId,
      unitId: _unitId,
      phone: phone,
    );
    if (isClosed || state.phone != phone) return;
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        lookupStatus: LookupStatus.found,
        lookup: value,
      ),
      Failure(:final failure) => state.copyWith(
        lookupStatus: LookupStatus.failed,
        lookupFailure: failure,
      ),
    });
  }

  /// The phone being typed changed: the previous look-up no longer applies.
  void phoneEdited() {
    if (state.phone == null) return;
    emit(
      AddMemberState(
        role: state.role,
        scheduled: state.scheduled,
        schedule: state.schedule,
      ),
    );
  }

  void roleChanged(MemberRole role) =>
      emit(state.copyWith(role: role, failure: null));

  void scheduledChanged({required bool scheduled}) =>
      emit(state.copyWith(scheduled: scheduled, failure: null));

  void scheduleChanged(List<WeeklyWindow> schedule) =>
      emit(state.copyWith(schedule: schedule, failure: null));

  void nameChanged(String name) =>
      emit(state.copyWith(fullName: name, failure: null));

  Future<void> submit({required int? slotsLeft}) async {
    final phone = state.phone;
    if (phone == null || !state.canSubmit(slotsLeft: slotsLeft)) return;
    emit(state.copyWith(submitting: true, failure: null));
    final result = await _units.addMember(
      contractId: _contractId,
      unitId: _unitId,
      phone: phone,
      role: state.role,
      schedule: state.scheduled ? state.schedule : const [],
      fullName: state.lookup?.existingName == null
          ? state.fullName.trim()
          : null,
    );
    if (isClosed) return;
    emit(switch (result) {
      Ok() => state.copyWith(submitting: false, added: true),
      Failure(:final failure) => state.copyWith(
        submitting: false,
        failure: failure,
      ),
    });
  }
}
