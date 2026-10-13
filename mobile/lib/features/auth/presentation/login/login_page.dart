import 'package:bluty/core/di/injection.dart';
import 'package:bluty/features/auth/data/session_store.dart';
import 'package:bluty/features/auth/domain/auth_failure.dart';
import 'package:bluty/features/auth/presentation/login/login_cubit.dart';
import 'package:bluty/features/auth/presentation/session/session_cubit.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<LoginCubit>(),
    child: const _LoginView(),
  );
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _phone = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _submit() => context.read<LoginCubit>().submit(_phone.text);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final session = context.watch<SessionCubit>().state;

    return BlocListener<LoginCubit, LoginState>(
      listener: (context, state) {
        if (state is LoginSucceeded) context.read<SessionCubit>().loggedIn();
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: BlocBuilder<LoginCubit, LoginState>(
                  builder: (context, state) {
                    final submitting = state is LoginSubmitting;
                    final error = switch (state) {
                      LoginFailed(:final failure) => _failureText(
                        l10n,
                        failure,
                      ),
                      _ => switch (session) {
                        Unauthenticated(:final reason) => _reasonText(
                          l10n,
                          reason,
                        ),
                        _ => null,
                      },
                    };
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          Icons.door_front_door_outlined,
                          size: 48,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.loginTitle,
                          style: theme.textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.loginSubtitle,
                          style: theme.textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),
                        TextField(
                          controller: _phone,
                          keyboardType: TextInputType.phone,
                          autofillHints: const [AutofillHints.telephoneNumber],
                          textInputAction: TextInputAction.done,
                          enabled: !submitting,
                          onSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            labelText: l10n.phoneLabel,
                            hintText: l10n.phoneHint,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        if (error != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            error,
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                        ],
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: submitting ? null : _submit,
                          child: submitting
                              ? const SizedBox.square(
                                  dimension: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(l10n.loginButton),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _failureText(AppLocalizations l10n, AuthFailure failure) =>
      switch (failure) {
        AuthFailure.invalidPhone => l10n.loginErrorInvalidPhone,
        AuthFailure.notRegistered => l10n.loginErrorNotRegistered,
        AuthFailure.deviceMismatch => l10n.loginErrorDeviceMismatch,
        AuthFailure.tooManyAttempts => l10n.loginErrorTooManyAttempts,
        AuthFailure.offline => l10n.loginErrorOffline,
        AuthFailure.unknown => l10n.loginErrorUnknown,
      };

  /// Why the previous session ended, if it was the server's doing.
  String? _reasonText(AppLocalizations l10n, SignedOutReason reason) =>
      switch (reason) {
        SignedOutReason.none => null,
        SignedOutReason.expired => l10n.signedOutExpired,
        SignedOutReason.deviceReleased => l10n.signedOutDeviceReleased,
        SignedOutReason.notRegistered => l10n.signedOutNotRegistered,
      };
}
