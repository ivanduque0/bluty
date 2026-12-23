import 'package:bluty/features/home/domain/profile_repository.dart';
import 'package:bluty/features/opening/domain/access_decision.dart';
import 'package:bluty/features/opening/domain/access_policy.dart';
import 'package:bluty/features/opening/domain/opening_membership.dart';
import 'package:bluty/features/opening/domain/opening_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'remote_gates_cubit.freezed.dart';

/// A gate of the active contract and what the synced data says about
/// opening it over the internet: only to grey it out, it can still be tried.
@freezed
abstract class RemoteGate with _$RemoteGate {
  const factory RemoteGate({
    required String gateId,
    required String name,
    required AccessDecision decision,
    @Default(GateType.unknown) GateType type,
  }) = _RemoteGate;
}

@freezed
sealed class RemoteGatesState with _$RemoteGatesState {
  const factory RemoteGatesState.loading() = RemoteGatesLoading;

  /// Every gate of the active contract, by name.
  const factory RemoteGatesState.loaded({
    required String membershipId,
    required String contractName,
    required List<RemoteGate> gates,
  }) = RemoteGatesLoaded;

  /// Nothing synced yet (or unreadable): no gates to show.
  const factory RemoteGatesState.empty() = RemoteGatesEmpty;
}

/// The gates to open over the internet: all of the active contract's,
/// whatever the data's validity (the backend decides with current data).
@injectable
class RemoteGatesCubit extends Cubit<RemoteGatesState> {
  RemoteGatesCubit(this._opening, this._profiles)
    : super(const RemoteGatesState.loading());

  final OpeningRepository _opening;
  final ProfileRepository _profiles;

  /// Also on coming back from an opening: a window may have started, a sync
  /// may have run.
  Future<void> load() async {
    try {
      final profile = await _profiles.watchProfile().first;
      final activeId = profile?.activeMembership?.id;
      final memberships = await _opening.memberships();
      final membership = memberships.where((m) => m.id == activeId).firstOrNull;
      if (membership == null) return _emit(const RemoteGatesState.empty());
      final now = DateTime.now();
      final gates = [
        for (final MapEntry(key: gateId, value: gate)
            in membership.gates.entries)
          RemoteGate(
            gateId: gateId,
            name: gate.name,
            type: gate.type,
            decision: evaluateInternetAccess(
              membership: membership,
              gateId: gateId,
              now: now,
            ),
          ),
      ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      _emit(
        RemoteGatesState.loaded(
          membershipId: membership.id,
          contractName: membership.contractName,
          gates: gates,
        ),
      );
      // Any error reading the phone's data: nothing to show.
      // ignore: avoid_catches_without_on_clauses
    } catch (_) {
      _emit(const RemoteGatesState.empty());
    }
  }

  void _emit(RemoteGatesState state) {
    if (!isClosed) emit(state);
  }
}
