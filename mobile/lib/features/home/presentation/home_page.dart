import 'dart:async';

import 'package:bluty/api/generated/models/app_membership_dto.dart';
import 'package:bluty/api/generated/models/app_membership_dto_role.dart';
import 'package:bluty/app/router.dart';
import 'package:bluty/core/config/app_config.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/features/auth/presentation/session/session_cubit.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:talker_flutter/talker_flutter.dart';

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
    final isDev = getIt<AppConfig>().isDev;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName),
        actions: [
          if (isDev)
            IconButton(
              tooltip: l10n.logs,
              icon: const Icon(Icons.bug_report_outlined),
              onPressed: () => LogsRoute(getIt<Talker>()).push<void>(context),
            ),
          IconButton(
            tooltip: l10n.logout,
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<SessionCubit>().logout(),
          ),
        ],
      ),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) => switch (state) {
          ProfileLoading() => const Center(child: CircularProgressIndicator()),
          ProfileFailed() => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.profileError),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => context.read<ProfileCubit>().load(),
                  child: Text(l10n.retry),
                ),
              ],
            ),
          ),
          ProfileLoaded(:final profile) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l10n.homeGreeting(profile.user.fullName),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              Text(
                l10n.myUnits,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (profile.memberships.isEmpty) Text(l10n.noUnits),
              for (final membership in profile.memberships)
                _MembershipTile(membership: membership),
            ],
          ),
        },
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
    return Card(
      child: ListTile(
        leading: const Icon(Icons.apartment_outlined),
        title: Text('${membership.unit.label} · ${membership.contract.name}'),
        subtitle: Text(
          membership.suspended ? '$role · ${l10n.suspended}' : role,
        ),
      ),
    );
  }
}
