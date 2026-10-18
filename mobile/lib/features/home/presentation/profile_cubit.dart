import 'package:bluty/core/result.dart';
import 'package:bluty/features/auth/domain/auth_failure.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/domain/profile_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'profile_cubit.freezed.dart';

@freezed
sealed class ProfileState with _$ProfileState {
  const factory ProfileState.loading() = ProfileLoading;
  const factory ProfileState.loaded(Profile profile) = ProfileLoaded;
  const factory ProfileState.failed(AuthFailure failure) = ProfileFailed;
}

/// Who is logged in and their units (from the API until the sync of stage 2
/// replaces the repository behind it).
@injectable
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._profiles) : super(const ProfileState.loading());

  final ProfileRepository _profiles;

  Future<void> load() async {
    emit(const ProfileState.loading());
    emit(switch (await _profiles.profile()) {
      Ok(:final value) => ProfileState.loaded(value),
      Failure(:final failure) => ProfileState.failed(failure),
    });
  }
}
