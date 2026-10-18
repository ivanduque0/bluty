import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:bluty/features/auth/presentation/session/session_cubit.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// "My profile": who is logged in, and logging out.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<ProfileCubit>()..watch(),
    child: const _ProfileView(),
  );
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton.outlined(
                    tooltip: l10n.back,
                    icon: const Icon(Icons.chevron_left_rounded),
                    onPressed: () => context.pop(),
                  ),
                  const SizedBox(width: 12),
                  Text(l10n.myProfile, style: text.titleLarge),
                ],
              ),
              const SizedBox(height: 18),
              Expanded(
                child: BlocBuilder<ProfileCubit, ProfileState>(
                  builder: (context, state) => switch (state) {
                    ProfileLoaded(:final profile) => ListView(
                      children: [_Identity(user: profile.user)],
                    ),
                    _ => const Center(child: CircularProgressIndicator()),
                  },
                ),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: c.dangerSoft,
                  foregroundColor: c.dangerText,
                  minimumSize: const Size.fromHeight(56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                icon: const Icon(Icons.logout_rounded),
                label: Text(l10n.logout),
                onPressed: () => context.read<SessionCubit>().logout(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The avatar with the initials, the full name and the phone.
class _Identity extends StatelessWidget {
  const _Identity({required this.user});

  final ProfileUser user;

  @override
  Widget build(BuildContext context) {
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          CircleAvatar(
            radius: 42,
            backgroundColor: c.primarySoft,
            child: Text(
              user.initials,
              style: text.headlineSmall?.copyWith(color: c.primaryText),
            ),
          ),
          const SizedBox(height: 8),
          Text(user.fullName, style: text.titleLarge),
          const SizedBox(height: 2),
          Text(user.displayPhone, style: text.bodyMedium),
        ],
      ),
    );
  }
}
