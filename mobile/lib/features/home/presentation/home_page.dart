import 'dart:async';

import 'package:bluty/app/router.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:bluty/core/widgets/action_tile.dart';
import 'package:bluty/core/widgets/status_chip.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/presentation/member_role_label.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:bluty/features/sync/domain/sync_validity.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Inicio: who is logged in, the active contract (and switching it) and how
/// long the synced data stays valid offline. Read from the phone, so it works
/// without internet.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<ProfileCubit>()..watch(),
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
                    onPressed: () => context.read<ProfileCubit>().watch(),
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            ),
          ),
          ProfileLoaded(:final profile) => RefreshIndicator(
            // A sync; the profile follows what it stores.
            onRefresh: () => context.read<ProfileCubit>().refresh(),
            child: ListView(
              padding: EdgeInsets.zero,
              // Pullable even when it fits the screen.
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                _Header(user: profile.user),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (profile.activeMembership case final active?)
                        _ActiveContractCard(
                          membership: active,
                          contractCount: profile.memberships.length,
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            l10n.noUnits,
                            style: text.bodyMedium?.copyWith(color: c.inkSoft),
                          ),
                        ),
                      if (profile.activeMembership case final active?
                          when active.role == MemberRole.primary &&
                              !active.suspended) ...[
                        const SizedBox(height: 14),
                        ActionTile(
                          icon: Icons.groups_outlined,
                          title: l10n.myUnit,
                          subtitle: l10n.myUnitSubtitle,
                          onTap: () => MyUnitRoute(
                            contractId: active.contractId,
                            unitId: active.unitId,
                          ).push<void>(context),
                        ),
                      ],
                      const SizedBox(height: 14),
                      ActionTile(
                        icon: Icons.person_outline_rounded,
                        title: l10n.myProfile,
                        subtitle: l10n.myProfileSubtitle,
                        accent: false,
                        onTap: () => const ProfileRoute().push<void>(context),
                      ),
                      const SizedBox(height: 14),
                      _ValidityLine(validity: profile.validity),
                    ],
                  ),
                ),
              ],
            ),
          ),
        },
      ),
    );
  }
}

/// The gradient header: greeting, first name and initials.
class _Header extends StatelessWidget {
  const _Header({required this.user});

  final ProfileUser user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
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
                    user.firstName,
                    style: text.headlineMedium?.copyWith(color: c.onHero),
                  ),
                ],
              ),
            ),
            CircleAvatar(
              radius: 23,
              backgroundColor: c.heroBadge,
              child: Text(
                user.initials,
                style: text.titleMedium?.copyWith(color: c.onHeroBadge),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The building being viewed, with the person's unit and role; with more than
/// one contract, the way to switch it.
class _ActiveContractCard extends StatelessWidget {
  const _ActiveContractCard({
    required this.membership,
    required this.contractCount,
  });

  final Membership membership;
  final int contractCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    final role = memberRoleLabel(l10n, membership.role);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: c.primarySoft,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.apartment_rounded,
                    size: 24,
                    color: c.primaryText,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.activeContract.toUpperCase(),
                        style: text.labelSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(membership.contractName, style: text.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        role.isEmpty
                            ? membership.unitLabel
                            : '${membership.unitLabel} · $role',
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (membership.suspended) ...[
                  const SizedBox(width: 8),
                  StatusChip(label: l10n.suspended, tone: ChipTone.warning),
                ],
              ],
            ),
            if (contractCount > 1) ...[
              const SizedBox(height: 14),
              Material(
                color: c.surfaceAlt,
                borderRadius: BorderRadius.circular(14),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => const ContractsRoute().push<void>(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.changeContract(contractCount),
                            style: text.labelLarge?.copyWith(
                              color: c.primaryText,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: c.primaryText,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "Up to date · valid N more days offline", or that the data expired. Kept
/// current while Inicio stays open: redrawn when the day count changes and when
/// the app comes back (timers may not run in the background).
class _ValidityLine extends StatefulWidget {
  const _ValidityLine({required this.validity});

  final SyncValidity validity;

  @override
  State<_ValidityLine> createState() => _ValidityLineState();
}

class _ValidityLineState extends State<_ValidityLine> {
  late final AppLifecycleListener _lifecycle;
  Timer? _nextChange;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    _schedule();
  }

  @override
  void didUpdateWidget(_ValidityLine oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.validity != widget.validity) _schedule();
  }

  @override
  void dispose() {
    _nextChange?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _refresh() {
    if (!mounted) return;
    setState(() {});
    _schedule();
  }

  /// The count drops when a whole day is used up, and the data expires at
  /// `validUntil`; a second later, to be past it.
  void _schedule() {
    _nextChange?.cancel();
    final now = DateTime.now();
    final validity = widget.validity;
    if (!validity.isValidAt(now)) return;
    final change = validity.validUntil.subtract(
      Duration(days: validity.daysLeftAt(now)),
    );
    _nextChange = Timer(
      change.difference(now) + const Duration(seconds: 1),
      _refresh,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    final validity = widget.validity;
    final valid = validity.isValidAt(now);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: valid ? c.primary : c.danger,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              valid
                  ? l10n.dataValid(validity.daysLeftAt(now))
                  : l10n.dataExpired,
              style: text.bodySmall?.copyWith(
                color: valid ? null : c.dangerText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
