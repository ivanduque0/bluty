import 'dart:async';

import 'package:bluty/app/router.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:bluty/core/widgets/status_chip.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/presentation/member_role_label.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:bluty/features/unit/domain/unit_failure.dart';
import 'package:bluty/features/unit/domain/unit_member.dart';
import 'package:bluty/features/unit/presentation/schedule_summary.dart';
import 'package:bluty/features/unit/presentation/unit_accesses_cubit.dart';
import 'package:bluty/features/unit/presentation/unit_accesses_tab.dart';
import 'package:bluty/features/unit/presentation/unit_members_cubit.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// "Mi unidad": a primary member's unit, its users and its access log.
/// Online only.
class MyUnitPage extends StatelessWidget {
  const MyUnitPage({required this.contractId, required this.unitId, super.key});

  final String contractId;
  final String unitId;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<ProfileCubit>()..watch()),
      BlocProvider(
        create: (_) {
          final cubit = getIt<UnitMembersCubit>();
          unawaited(cubit.load(contractId: contractId, unitId: unitId));
          return cubit;
        },
      ),
      // Created (and loaded) when "Registro de accesos" is first shown;
      // kept while the page is open, so switching tabs doesn't reload it.
      BlocProvider(
        create: (_) {
          final cubit = getIt<UnitAccessesCubit>();
          unawaited(cubit.start(contractId: contractId, unitId: unitId));
          return cubit;
        },
      ),
    ],
    child: _MyUnitView(contractId: contractId, unitId: unitId),
  );
}

class _MyUnitView extends StatelessWidget {
  const _MyUnitView({required this.contractId, required this.unitId});

  final String contractId;
  final String unitId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final profile = switch (context.watch<ProfileCubit>().state) {
      ProfileLoaded(:final profile) => profile,
      _ => null,
    };
    final membership = profile?.memberships
        .where((m) => m.unitId == unitId)
        .firstOrNull;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.myUnit, style: text.titleLarge),
                          if (membership != null)
                            Text(
                              '${membership.unitLabel} · '
                              '${membership.contractName}',
                              style: text.bodySmall,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TabBar(
                  tabs: [
                    Tab(text: l10n.unitUsers),
                    Tab(text: l10n.accessLog),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: TabBarView(
                    children: [
                      _UsersTab(
                        contractId: contractId,
                        unitId: unitId,
                        selfUserId: profile?.user.id,
                      ),
                      UnitAccessesTab(unitId: unitId),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _RoleFilter { all, secondaries, employees }

class _UsersTab extends StatefulWidget {
  const _UsersTab({
    required this.contractId,
    required this.unitId,
    required this.selfUserId,
  });

  final String contractId;
  final String unitId;
  final String? selfUserId;

  @override
  State<_UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends State<_UsersTab> {
  _RoleFilter _filter = _RoleFilter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<UnitMembersCubit, UnitMembersState>(
      builder: (context, state) => switch (state) {
        UnitMembersLoading() => const Center(
          child: CircularProgressIndicator(),
        ),
        UnitMembersFailed(:final failure) => _Failure(failure: failure),
        UnitMembersLoaded(:final members) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _list(context, members)),
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.addUser),
                onPressed: () => _add(context, members),
              ),
            ),
          ],
        ),
      },
    );
  }

  /// Back with `true` once someone was added: the list (and the slots used)
  /// then reloads.
  Future<void> _add(BuildContext context, List<UnitMember> members) async {
    final cubit = context.read<UnitMembersCubit>();
    final added = await AddMemberRoute(
      contractId: widget.contractId,
      unitId: widget.unitId,
      $extra: members,
    ).push<bool>(context);
    if (added ?? false) await cubit.reload();
  }

  /// Back with `true` once anything changed: the list then reloads.
  Future<void> _edit(BuildContext context, UnitMember member) async {
    final cubit = context.read<UnitMembersCubit>();
    final changed = await EditMemberRoute(
      contractId: widget.contractId,
      unitId: widget.unitId,
      membershipId: member.membershipId,
      $extra: member,
    ).push<bool>(context);
    if (changed ?? false) await cubit.reload();
  }

  Widget _list(BuildContext context, List<UnitMember> members) {
    final l10n = AppLocalizations.of(context);
    return RefreshIndicator(
      onRefresh: () => context.read<UnitMembersCubit>().refresh(),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        // Pullable even when it fits the screen.
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final (filter, label) in [
                (_RoleFilter.all, l10n.filterAll(members.length)),
                (_RoleFilter.secondaries, l10n.filterSecondaries),
                (_RoleFilter.employees, l10n.filterEmployees),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: _filter == filter,
                  onSelected: (_) => setState(() => _filter = filter),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (index, member)
                    in members.where(_shown).indexed) ...[
                  if (index > 0) const Divider(height: 1),
                  _MemberRow(
                    member: member,
                    isSelf: member.userId == widget.selfUserId,
                    onTap: member.manageable
                        ? () => _edit(context, member)
                        : null,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _shown(UnitMember member) => switch (_filter) {
    _RoleFilter.all => true,
    _RoleFilter.secondaries => member.role == MemberRole.secondary,
    _RoleFilter.employees => member.role == MemberRole.employee,
  };
}

/// Initials, name ("(tú)" for oneself), what matters about them (suspended,
/// their schedule, or their phone) and their role. Tappable when manageable.
class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.member, required this.isSelf, this.onTap});

  final UnitMember member;
  final bool isSelf;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    final role = memberRoleLabel(l10n, member.role);
    final (subtitle, subtitleColor) = member.suspended
        ? (l10n.suspended, c.warning)
        : member.scheduled && member.schedule.isNotEmpty
        ? (scheduleSummary(l10n, member.schedule), null)
        : (formatPhone(member.phone), null);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: member.suspended ? c.warningSoft : c.primarySoft,
              child: Text(
                initialsOf(member.fullName),
                style: text.labelLarge?.copyWith(
                  color: member.suspended ? c.warning : c.primaryText,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isSelf ? l10n.memberYou(member.fullName) : member.fullName,
                    style: text.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: text.bodySmall?.copyWith(color: subtitleColor),
                  ),
                ],
              ),
            ),
            if (role.isNotEmpty) ...[
              const SizedBox(width: 8),
              StatusChip(
                label: role,
                tone: member.role == MemberRole.primary
                    ? ChipTone.primary
                    : ChipTone.neutral,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Failure extends StatelessWidget {
  const _Failure({required this.failure});

  final UnitFailure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(switch (failure) {
            UnitFailure.offline => l10n.unitOffline,
            UnitFailure.notAllowed => l10n.unitNotAllowed,
            UnitFailure.unknown => l10n.unitError,
          }, textAlign: TextAlign.center),
          if (failure != UnitFailure.notAllowed) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => context.read<UnitMembersCubit>().reload(),
              child: Text(l10n.retry),
            ),
          ],
        ],
      ),
    );
  }
}
