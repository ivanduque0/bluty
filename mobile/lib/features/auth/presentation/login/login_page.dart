import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:bluty/core/widgets/brand_mark.dart';
import 'package:bluty/core/widgets/info_banner.dart';
import 'package:bluty/features/auth/domain/auth_failure.dart';
import 'package:bluty/features/auth/domain/phone_country.dart';
import 'package:bluty/features/auth/domain/signed_out_reason.dart';
import 'package:bluty/features/auth/presentation/login/login_cubit.dart';
import 'package:bluty/features/auth/presentation/session/session_cubit.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:country_picker/country_picker.dart';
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
  PhoneCountry _country = PhoneCountry.fallback;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _submit() =>
      context.read<LoginCubit>().submit(_country.toE164(_phone.text));

  void _pickCountry() {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    showCountryPicker(
      context: context,
      showPhoneCode: true,
      favorite: [PhoneCountry.fallback.isoCode],
      countryListTheme: CountryListThemeData(
        backgroundColor: c.background,
        textStyle: text.bodyLarge,
        searchTextStyle: text.bodyLarge,
        bottomSheetHeight: MediaQuery.sizeOf(context).height * 0.8,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        inputDecoration: InputDecoration(
          hintText: l10n.countrySearch,
          prefixIcon: Icon(Icons.search_rounded, color: c.inkMuted),
        ),
      ),
      onSelect: (country) => setState(
        () => _country = PhoneCountry(
          isoCode: country.countryCode,
          dialCode: country.phoneCode,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    final session = context.watch<SessionCubit>().state;
    final signedOut = switch (session) {
      Unauthenticated(:final reason) => _reasonText(l10n, reason),
      _ => null,
    };

    return BlocListener<LoginCubit, LoginState>(
      listener: (context, state) {
        if (state is LoginSucceeded) context.read<SessionCubit>().loggedIn();
      },
      child: Scaffold(
        backgroundColor: c.heroBottom,
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [c.heroTop, c.heroBottom],
            ),
          ),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _Hero(tagline: l10n.loginTagline)),
              SliverFillRemaining(
                hasScrollBody: false,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: c.background,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                  ),
                  padding: EdgeInsets.fromLTRB(
                    24,
                    32,
                    24,
                    24 + MediaQuery.viewPaddingOf(context).bottom,
                  ),
                  child: BlocBuilder<LoginCubit, LoginState>(
                    builder: (context, state) {
                      final submitting = state is LoginSubmitting;
                      final error = switch (state) {
                        LoginFailed(:final failure) => _failureText(
                          l10n,
                          failure,
                        ),
                        _ => null,
                      };
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(l10n.loginTitle, style: text.headlineSmall),
                          const SizedBox(height: 6),
                          Text(
                            l10n.loginSubtitle,
                            style: text.bodyMedium?.copyWith(color: c.inkSoft),
                          ),
                          const SizedBox(height: 20),
                          Text(l10n.phoneLabel, style: text.labelMedium),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _phone,
                            keyboardType: TextInputType.phone,
                            autofillHints: const [
                              AutofillHints.telephoneNumber,
                            ],
                            textInputAction: TextInputAction.done,
                            enabled: !submitting,
                            onSubmitted: (_) => _submit(),
                            style: text.bodyLarge,
                            decoration: InputDecoration(
                              hintText: l10n.phoneHint,
                              prefixIcon: _CountryCodeButton(
                                dialCode: _country.dialCode,
                                tooltip: l10n.countryCode,
                                onPressed: submitting ? null : _pickCountry,
                              ),
                              error: error == null ? null : _FieldError(error),
                            ),
                          ),
                          const SizedBox(height: 20),
                          if (signedOut != null) ...[
                            InfoBanner(
                              tone: BannerTone.warning,
                              message: signedOut,
                            ),
                            const SizedBox(height: 12),
                          ],
                          InfoBanner(
                            tone: BannerTone.info,
                            message: l10n.loginBindingInfo,
                          ),
                          const Spacer(),
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: submitting ? null : _submit,
                            child: submitting
                                ? SizedBox.square(
                                    dimension: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: c.onPrimary,
                                    ),
                                  )
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(l10n.loginButton),
                                      const SizedBox(width: 8),
                                      const Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 20,
                                      ),
                                    ],
                                  ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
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

/// The logo, the name and the tagline over the gradient.
class _Hero extends StatelessWidget {
  const _Hero({required this.tagline});

  final String tagline;

  @override
  Widget build(BuildContext context) {
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(
        top: MediaQuery.viewPaddingOf(context).top + 48,
        bottom: 40,
      ),
      child: Column(
        children: [
          const BrandMark(),
          const SizedBox(height: 16),
          Text(
            'bluty',
            style: text.displaySmall?.copyWith(fontSize: 36, color: c.onHero),
          ),
          const SizedBox(height: 8),
          Text(tagline, style: text.bodyMedium?.copyWith(color: c.onHeroSoft)),
        ],
      ),
    );
  }
}

/// "+58 ⌄" at the start of the phone field; opens the country picker.
class _CountryCodeButton extends StatelessWidget {
  const _CountryCodeButton({
    required this.dialCode,
    required this.tooltip,
    required this.onPressed,
  });

  final String dialCode;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = BlutyColors.of(context);

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.only(left: 16, right: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('+$dialCode', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(width: 4),
              Icon(Icons.expand_more_rounded, size: 18, color: c.inkMuted),
              const SizedBox(width: 12),
              Container(width: 1, height: 24, color: c.line),
            ],
          ),
        ),
      ),
    );
  }
}

/// Under the phone field, in red, with an icon.
class _FieldError extends StatelessWidget {
  const _FieldError(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final c = BlutyColors.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(
            Icons.error_outline_rounded,
            size: 16,
            color: c.dangerText,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            message,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: c.dangerText),
          ),
        ),
      ],
    );
  }
}
