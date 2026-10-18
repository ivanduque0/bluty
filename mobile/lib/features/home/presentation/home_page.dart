import 'dart:async';

import 'package:bluty/api/generated/models/app_membership_dto.dart';
import 'package:bluty/api/generated/models/app_membership_dto_role.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:bluty/core/widgets/action_tile.dart';
import 'package:bluty/core/widgets/status_chip.dart';
import 'package:bluty/features/auth/presentation/session/session_cubit.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Who is logged in and their units. Stage 2 adds the gates and opening them.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final cubit = getIt<ProfileCubit>();
      unawaited(cubit.load());
      return cubit;
    },
    child: const _HomeView(),
  );
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) => switch (state) {
          ProfileLoading() => const Center(child: CircularProgressIndicator()),
          ProfileFailed() => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.profileError, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () => context.read<ProfileCubit>().load(),
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            ),
          ),
          ProfileLoaded(:final profile) => ListView(
            padding: EdgeInsets.zero,
            children: [
              _Header(fullName: profile.user.fullName),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 10),
                      child: Text(
                        l10n.myUnits.toUpperCase(),
                        style: text.labelSmall,
                      ),
                    ),
                    if (profile.memberships.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          l10n.noUnits,
                          style: text.bodyMedium?.copyWith(color: c.inkSoft),
                        ),
                      ),
                    for (final membership in profile.memberships) ...[
                      _MembershipTile(membership: membership),
                      const SizedBox(height: 14),
                    ],
                  ],
                ),
              ),
            ],
          ),
        },
      ),
    );
  }
}

/// The gradient header: greeting, first name, initials, and log out (until
/// "My profile" takes it over).
class _Header extends StatelessWidget {
  const _Header({required this.fullName});

  final String fullName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    final names = fullName.trim().split(RegExp(r'\s+'));
    final initials = names.take(2).map((n) => n.characters.first).join();
    final greeting = switch (DateTime.now().hour) {
      < 12 => l10n.greetingMorning,
      < 19 => l10n.greetingAfternoon,
      _ => l10n.greetingEvening,
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.heroTop, c.headerBottom],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          MediaQuery.viewPaddingOf(context).top + 20,
          12,
          26,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    greeting,
                    style: text.bodyMedium?.copyWith(color: c.onHeroSoft),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    names.first,
                    style: text.headlineMedium?.copyWith(color: c.onHero),
                  ),
                ],
              ),
            ),
            CircleAvatar(
              radius: 23,
              backgroundColor: c.heroBadge,
              child: Text(
                initials.toUpperCase(),
                style: text.titleMedium?.copyWith(color: c.onHeroBadge),
              ),
            ),
            IconButton(
              tooltip: l10n.logout,
              color: c.onHero,
              icon: const Icon(Icons.logout_rounded),
              onPressed: () => context.read<SessionCubit>().logout(),
            ),
          ],
        ),
      ),
    );
  }
}

class _MembershipTile extends StatelessWidget {
  const _MembershipTile({required this.membership});

  final AppMembershipDto membership;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final role = switch (membership.role) {
      AppMembershipDtoRole.primary => l10n.rolePrimary,
      AppMembershipDtoRole.secondary => l10n.roleSecondary,
      AppMembershipDtoRole.employee => l10n.roleEmployee,
      AppMembershipDtoRole.$unknown => '',
    };
    return ActionTile(
      icon: Icons.apartment_rounded,
      title: membership.contract.name,
      subtitle: role.isEmpty
          ? membership.unit.label
          : '${membership.unit.label} · $role',
      trailing: membership.suspended
          ? StatusChip(label: l10n.suspended, tone: ChipTone.warning)
          : null,
    );
  }
}
