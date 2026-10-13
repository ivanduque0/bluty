import 'package:bluty/api/generated/models/app_profile_dto.dart';
import 'package:bluty/core/result.dart';
import 'package:bluty/features/auth/data/auth_repository.dart';
import 'package:bluty/features/auth/domain/auth_failure.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'profile_cubit.freezed.dart';

@freezed
sealed class ProfileState with _$ProfileState {
  const factory ProfileState.loading() = ProfileLoading;
  const factory ProfileState.loaded(AppProfileDto profile) = ProfileLoaded;
  const factory ProfileState.failed(AuthFailure failure) = ProfileFailed;
}

/// Who is logged in and their units (until the sync of stage 2 replaces it
/// offline).
@injectable
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._auth) : super(const ProfileState.loading());

  final AuthRepository _auth;

  Future<void> load() async {
    emit(const ProfileState.loading());
    emit(switch (await _auth.profile()) {
      Ok(:final value) => ProfileState.loaded(value),
      Failure(:final failure) => ProfileState.failed(failure),
    });
  }
}
