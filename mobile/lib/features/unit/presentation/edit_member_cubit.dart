import 'dart:async';

import 'package:bluty/core/result.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/unit/domain/edit_member_failure.dart';
import 'package:bluty/features/unit/domain/member_restrictions.dart';
import 'package:bluty/features/unit/domain/unit_member.dart';
import 'package:bluty/features/unit/domain/unit_repository.dart';
import 'package:bluty/features/unit/domain/weekly_schedule.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'edit_member_cubit.freezed.dart';

enum RestrictionsStatus { loading, loaded, failed }

@freezed
abstract class EditMemberState with _$EditMemberState {
  const factory EditMemberState({
    /// As the backend last answered.
    required UnitMember member,

    /// "Por horario" chosen; with no windows yet it isn't saved.
    required bool scheduled,

    /// The windows shown; empty and unsaved while "Por horario" has none.
    required List<WeeklyWindow> schedule,
    @Default(RestrictionsStatus.loading) RestrictionsStatus restrictionsStatus,
    @Default(MemberRestrictions()) MemberRestrictions restrictions,

    /// A change is being saved: nothing else is sent meanwhile.
    @Default(false) bool busy,
    EditMemberFailure? failure,

    /// Something was saved: "Mi unidad" reloads on leaving.
    @Default(false) bool changed,
    @Default(false) bool removed,
  }) = _EditMemberState;
}

/// "Editar usuario": each change is saved as it's made.
@injectable
class EditMemberCubit extends Cubit<EditMemberState> {
  EditMemberCubit(this._units, @factoryParam UnitMember member)
    : super(
        EditMemberState(
          member: member,
          scheduled: member.scheduled,
          schedule: member.schedule,
        ),
      );

  final UnitRepository _units;
  late String _contractId;
  late String _unitId;

  void start({required String contractId, required String unitId}) {
    _contractId = contractId;
    _unitId = unitId;
    unawaited(loadRestrictions());
  }

  Future<void> loadRestrictions() async {
    if (state.restrictionsStatus != RestrictionsStatus.loading) {
      emit(state.copyWith(restrictionsStatus: RestrictionsStatus.loading));
    }
    final result = await _units.restrictions(
      contractId: _contractId,
      unitId: _unitId,
      membershipId: state.member.membershipId,
    );
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        restrictionsStatus: RestrictionsStatus.loaded,
        restrictions: value,
      ),
      Failure() => state.copyWith(
        restrictionsStatus: RestrictionsStatus.failed,
      ),
    });
  }

  Future<void> roleChanged(MemberRole role) async {
    if (role == state.member.role || state.busy) return;
    emit(state.copyWith(busy: true, failure: null));
    await _saveMember(
      _units.updateMember(
        contractId: _contractId,
        unitId: _unitId,
        membershipId: state.member.membershipId,
        role: role,
      ),
      keepUnsavedSchedule: true,
    );
  }

  Future<void> scheduledChanged({required bool scheduled}) async {
    if (scheduled == state.scheduled || state.busy) return;
    if (scheduled) {
      // Nothing to save until there's a window.
      emit(state.copyWith(scheduled: true, failure: null));
      return;
    }
    if (!state.member.scheduled) {
      // Back to "Siempre" before any window: it already is.
      emit(state.copyWith(scheduled: false, schedule: const [], failure: null));
      return;
    }
    await _saveSchedule(const []);
  }

  Future<void> scheduleChanged(List<WeeklyWindow> schedule) async {
    if (state.busy) return;
    if (schedule.isEmpty) {
      // No hours would mean at any time: only "Siempre" says that.
      emit(state.copyWith(schedule: const [], failure: null));
      return;
    }
    await _saveSchedule(schedule);
  }

  Future<void> _saveSchedule(List<WeeklyWindow> schedule) async {
    emit(
      state.copyWith(
        scheduled: schedule.isNotEmpty,
        schedule: schedule,
        busy: true,
        failure: null,
      ),
    );
    await _saveMember(
      _units.updateMember(
        contractId: _contractId,
        unitId: _unitId,
        membershipId: state.member.membershipId,
        schedule: schedule,
      ),
    );
  }

  Future<void> setSuspended({required bool suspended}) async {
    final member = state.member;
    if (suspended == member.suspended || state.busy) return;
    if (member.suspendedByAdministration) return;
    emit(state.copyWith(busy: true, failure: null));
    await _saveMember(
      _units.setSuspended(
        contractId: _contractId,
        unitId: _unitId,
        membershipId: member.membershipId,
        suspended: suspended,
      ),
    );
  }

  Future<void> remove() async {
    if (state.busy) return;
    emit(state.copyWith(busy: true, failure: null));
    final result = await _units.removeMember(
      contractId: _contractId,
      unitId: _unitId,
      membershipId: state.member.membershipId,
    );
    if (isClosed) return;
    emit(switch (result) {
      Ok() => state.copyWith(busy: false, removed: true, changed: true),
      Failure(:final failure) => state.copyWith(busy: false, failure: failure),
    });
  }

  Future<void> setGateAllowed(String gateId, {required bool allowed}) async {
    final by = state.restrictions.gates[gateId];
    if (state.busy || (by == null) == allowed) return;
    if (by == RestrictedBy.administration) return;
    final gates = {...state.restrictions.gates};
    if (allowed) {
      gates.remove(gateId);
    } else {
      gates[gateId] = RestrictedBy.primary;
    }
    await _saveRestrictions(
      _units.setGateAllowed(
        contractId: _contractId,
        unitId: _unitId,
        membershipId: state.member.membershipId,
        gateId: gateId,
        allowed: allowed,
      ),
      state.restrictions.copyWith(gates: gates),
    );
  }

  /// Opening over Bluetooth or the internet, each on its own.
  Future<void> setServiceAllowed(
    OpeningService service, {
    required bool allowed,
  }) async {
    final by = state.restrictions.services[service];
    if (state.busy || (by == null) == allowed) return;
    if (by == RestrictedBy.administration) return;
    final services = {...state.restrictions.services};
    if (allowed) {
      services.remove(service);
    } else {
      services[service] = RestrictedBy.primary;
    }
    await _saveRestrictions(
      _units.setServiceAllowed(
        contractId: _contractId,
        unitId: _unitId,
        membershipId: state.member.membershipId,
        service: service,
        allowed: allowed,
      ),
      state.restrictions.copyWith(services: services),
    );
  }

  Future<void> _saveRestrictions(
    Future<Result<void, EditMemberFailure>> request,
    MemberRestrictions saved,
  ) async {
    emit(state.copyWith(busy: true, failure: null));
    final result = await request;
    if (isClosed) return;
    emit(switch (result) {
      Ok() => state.copyWith(busy: false, restrictions: saved),
      Failure(:final failure) => state.copyWith(busy: false, failure: failure),
    });
  }

  /// On failure, what's shown goes back to what is saved. With
  /// [keepUnsavedSchedule] (saving something else), "Por horario" still
  /// without a window stays as chosen.
  Future<void> _saveMember(
    Future<Result<UnitMember, EditMemberFailure>> request, {
    bool keepUnsavedSchedule = false,
  }) async {
    final result = await request;
    if (isClosed) return;
    final member = switch (result) {
      Ok(:final value) => value,
      Failure() => state.member,
    };
    final keep =
        keepUnsavedSchedule && state.scheduled && state.schedule.isEmpty;
    emit(
      state.copyWith(
        member: member,
        scheduled: keep || member.scheduled,
        schedule: keep ? const [] : member.schedule,
        busy: false,
        failure: switch (result) {
          Ok() => null,
          Failure(:final failure) => failure,
        },
        changed: state.changed || result is Ok,
      ),
    );
  }
}
