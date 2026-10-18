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
                      children: [
                        _Identity(user: profile.user),
                        const SizedBox(height: 18),
                        _SettingsCard(
                          rows: [
                            if (profile.device case final device?)
                              _BoundPhoneRow(device: device),
                          ],
                        ),
                      ],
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

/// The white card of settings rows, separated by thin lines; nothing without
/// rows.
class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (index, row) in rows.indexed) ...[
            if (index > 0) const Divider(height: 1),
            row,
          ],
        ],
      ),
    );
  }
}

/// One row of the card: a teal icon, a title and a subtitle.
class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;

    return InkWell(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 22, color: c.primaryText),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleSmall),
                  const SizedBox(height: 2),
                  Text(subtitle, style: text.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Pixel 8 · since October 1": the phone only this account logs in from.
class _BoundPhoneRow extends StatelessWidget {
  const _BoundPhoneRow({required this.device});

  final BoundDevice device;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final since = device.boundAt.toLocal();
    return _SettingRow(
      icon: Icons.smartphone_rounded,
      title: l10n.boundPhone,
      subtitle: switch (device.name) {
        final name? => l10n.boundPhoneSince(name, since),
        null => l10n.boundPhoneSinceUnnamed(since),
      },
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
