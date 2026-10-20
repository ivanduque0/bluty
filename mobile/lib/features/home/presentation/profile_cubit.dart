import 'dart:async';

import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/domain/profile_repository.dart';
import 'package:bluty/features/sync/presentation/sync_scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'profile_cubit.freezed.dart';

@freezed
sealed class ProfileState with _$ProfileState {
  /// Also while waiting for the first sync.
  const factory ProfileState.loading() = ProfileLoading;
  const factory ProfileState.loaded(Profile profile) = ProfileLoaded;

  /// The phone couldn't read its own data.
  const factory ProfileState.failed() = ProfileFailed;
}

/// Who is logged in and their units, from the local database: follows each
/// sync and the contract chosen on the phone.
@injectable
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._profiles, this._scheduler)
    : super(const ProfileState.loading());

  final ProfileRepository _profiles;
  final SyncScheduler _scheduler;
  StreamSubscription<Profile?>? _subscription;

  /// Also to retry after a failure.
  void watch() {
    unawaited(_subscription?.cancel());
    emit(const ProfileState.loading());
    _subscription = _profiles.watchProfile().listen(
      (profile) => emit(
        profile == null
            ? const ProfileState.loading()
            : ProfileState.loaded(profile),
      ),
      onError: (Object _) => emit(const ProfileState.failed()),
    );
  }

  /// Pull to refresh or "Actualizar ahora": a sync; the profile follows what
  /// it stores. True if the data was updated.
  Future<bool> refresh() => _scheduler.refresh();

  /// Shows [membershipId]'s contract; the stored profile then updates. False
  /// if the phone couldn't keep the choice.
  Future<bool> choose(String membershipId) async {
    try {
      await _profiles.setActiveMembership(membershipId);
      // The new contract's data (e.g. its limits) up to date.
      _scheduler.syncNow();
      return true;
      // Any storage error: the page tells the person and stays.
      // ignore: avoid_catches_without_on_clauses
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
