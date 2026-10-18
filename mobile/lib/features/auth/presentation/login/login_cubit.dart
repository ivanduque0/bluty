import 'package:bluty/core/result.dart';
import 'package:bluty/features/auth/domain/auth_failure.dart';
import 'package:bluty/features/auth/domain/auth_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'login_cubit.freezed.dart';

@freezed
sealed class LoginState with _$LoginState {
  const factory LoginState.idle() = LoginIdle;
  const factory LoginState.submitting() = LoginSubmitting;
  const factory LoginState.failed(AuthFailure failure) = LoginFailed;
  const factory LoginState.succeeded() = LoginSucceeded;
}

/// Logging in with only a phone number; the phone itself is the second factor.
@injectable
class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._auth) : super(const LoginState.idle());

  final AuthRepository _auth;

  Future<void> submit(String phone) async {
    // A second tap while waiting does nothing.
    if (state is LoginSubmitting) return;
    if (phone.trim().isEmpty) {
      return emit(const LoginState.failed(AuthFailure.invalidPhone));
    }
    emit(const LoginState.submitting());
    emit(switch (await _auth.login(phone)) {
      Ok() => const LoginState.succeeded(),
      Failure(:final failure) => LoginState.failed(failure),
    });
  }
}
