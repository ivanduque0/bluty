import 'package:bluty/core/result.dart';
import 'package:bluty/features/unit/domain/unit_access.dart';
import 'package:bluty/features/unit/domain/unit_failure.dart';
import 'package:bluty/features/unit/domain/unit_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'unit_accesses_cubit.freezed.dart';

enum AccessesStatus { loading, loaded, failed }

@freezed
abstract class UnitAccessesState with _$UnitAccessesState {
  const factory UnitAccessesState({
    @Default(AccessesStatus.loading) AccessesStatus status,

    /// Newest first, every page loaded so far.
    @Default(<UnitAccess>[]) List<UnitAccess> items,

    /// For the next page; null when there are no more.
    String? nextCursor,
    @Default(false) bool loadingMore,

    /// The next page failed: what's shown stays, and it can be retried.
    @Default(false) bool moreFailed,

    /// Why the first page failed.
    UnitFailure? failure,

    /// The last pull to refresh failed: the log shown is the one before.
    @Default(false) bool refreshFailed,
    @Default(AccessFilters()) AccessFilters filters,
  }) = _UnitAccessesState;
}

/// The unit's access log ("Accesos"): pages as it scrolls, filters, search.
@injectable
class UnitAccessesCubit extends Cubit<UnitAccessesState> {
  UnitAccessesCubit(this._units) : super(const UnitAccessesState());

  final UnitRepository _units;
  late String _contractId;
  late String _unitId;

  /// Bumped on each reload: an answer for older filters is dropped.
  int _generation = 0;

  Future<void> start({required String contractId, required String unitId}) {
    _contractId = contractId;
    _unitId = unitId;
    return _load(state.filters);
  }

  Future<void> retry() => _load(state.filters);

  /// From "Filtrar accesos"; the search typed stays.
  Future<void> applyFilters(AccessFilters filters) =>
      _load(filters.copyWith(search: state.filters.search));

  /// Searched from 2 characters; until then, everyone.
  Future<void> searchChanged(String text) async {
    final trimmed = text.trim();
    final search = trimmed.length >= 2 ? trimmed : '';
    if (search == state.filters.search) return;
    await _load(state.filters.copyWith(search: search));
  }

  /// Pull to refresh: the log stays shown until the first page comes. It
  /// drops a next page on its way, so that one is no longer loading.
  Future<void> refresh() async {
    final generation = ++_generation;
    if (state.refreshFailed) emit(state.copyWith(refreshFailed: false));
    final result = await _page(state.filters);
    if (isClosed || generation != _generation) return;
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        status: AccessesStatus.loaded,
        items: value.items,
        nextCursor: value.nextCursor,
        loadingMore: false,
        moreFailed: false,
        failure: null,
      ),
      Failure() => state.copyWith(loadingMore: false, refreshFailed: true),
    });
  }

  Future<void> loadMore() async {
    final cursor = state.nextCursor;
    if (state.status != AccessesStatus.loaded ||
        cursor == null ||
        state.loadingMore) {
      return;
    }
    final generation = _generation;
    emit(state.copyWith(loadingMore: true, moreFailed: false));
    final result = await _page(state.filters, cursor: cursor);
    if (isClosed || generation != _generation) return;
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        items: [...state.items, ...value.items],
        nextCursor: value.nextCursor,
        loadingMore: false,
      ),
      Failure() => state.copyWith(loadingMore: false, moreFailed: true),
    });
  }

  Future<void> _load(AccessFilters filters) async {
    final generation = ++_generation;
    final loading = UnitAccessesState(filters: filters);
    if (state != loading) emit(loading);
    final result = await _page(filters);
    if (isClosed || generation != _generation) return;
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        status: AccessesStatus.loaded,
        items: value.items,
        nextCursor: value.nextCursor,
      ),
      Failure(:final failure) => state.copyWith(
        status: AccessesStatus.failed,
        failure: failure,
      ),
    });
  }

  Future<Result<AccessPage, UnitFailure>> _page(
    AccessFilters filters, {
    String? cursor,
  }) => _units.accesses(
    contractId: _contractId,
    unitId: _unitId,
    filters: filters,
    cursor: cursor,
  );
}
