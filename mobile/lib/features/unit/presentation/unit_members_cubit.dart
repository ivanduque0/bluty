import 'package:bluty/core/result.dart';
import 'package:bluty/features/sync/presentation/sync_scheduler.dart';
import 'package:bluty/features/unit/domain/unit_failure.dart';
import 'package:bluty/features/unit/domain/unit_member.dart';
import 'package:bluty/features/unit/domain/unit_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'unit_members_cubit.freezed.dart';

@freezed
sealed class UnitMembersState with _$UnitMembersState {
  const factory UnitMembersState.loading() = UnitMembersLoading;
  const factory UnitMembersState.loaded(List<UnitMember> members) =
      UnitMembersLoaded;
  const factory UnitMembersState.failed(UnitFailure failure) =
      UnitMembersFailed;
}

/// The unit's members, from the backend ("Mi unidad" works online only).
@injectable
class UnitMembersCubit extends Cubit<UnitMembersState> {
  UnitMembersCubit(this._units, this._scheduler)
    : super(const UnitMembersState.loading());

  final UnitRepository _units;
  final SyncScheduler _scheduler;
  String? _contractId;
  String? _unitId;

  Future<void> load({required String contractId, required String unitId}) {
    _contractId = contractId;
    _unitId = unitId;
    // The contract's limits per role come with the sync: fresh before adding.
    _scheduler.syncNow();
    return reload();
  }

  /// Again, e.g. after adding, editing or removing someone.
  Future<void> reload() => _fetch(showLoading: true);

  /// Pull to refresh: a sync (the contract's limits) and the members again,
  /// keeping the list on screen meanwhile.
  Future<void> refresh() async {
    await _scheduler.refresh();
    await _fetch(showLoading: false);
  }

  Future<void> _fetch({required bool showLoading}) async {
    final (contractId, unitId) = (_contractId, _unitId);
    if (contractId == null || unitId == null || isClosed) return;
    if (showLoading) emit(const UnitMembersState.loading());
    final result = await _units.members(contractId: contractId, unitId: unitId);
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value) => UnitMembersState.loaded(value),
      Failure(:final failure) => UnitMembersState.failed(failure),
    });
  }
}
