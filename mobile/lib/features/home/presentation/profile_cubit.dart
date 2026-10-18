import 'dart:async';

import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/domain/profile_repository.dart';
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
  ProfileCubit(this._profiles) : super(const ProfileState.loading());

  final ProfileRepository _profiles;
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

  /// Shows [membershipId]'s contract; the stored profile then updates. False
  /// if the phone couldn't keep the choice.
  Future<bool> choose(String membershipId) async {
    try {
      await _profiles.setActiveMembership(membershipId);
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
