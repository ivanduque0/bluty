import 'dart:async';

import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/presentation/member_role_label.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:bluty/features/unit/domain/edit_member_failure.dart';
import 'package:bluty/features/unit/domain/member_restrictions.dart';
import 'package:bluty/features/unit/domain/unit_member.dart';
import 'package:bluty/features/unit/presentation/edit_member_cubit.dart';
import 'package:bluty/features/unit/presentation/weekly_schedule_editor.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// "Editar usuario": a secondary member or an employee of the unit. Pops
/// whether anything changed, so "Mi unidad" reloads.
class EditMemberPage extends StatelessWidget {
  const EditMemberPage({
    required this.contractId,
    required this.unitId,
    required this.member,
    super.key,
  });

  final String contractId;
  final String unitId;
  final UnitMember member;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<ProfileCubit>()..watch()),
      BlocProvider(
        create: (_) =>
            getIt<EditMemberCubit>(param1: member)
              ..start(contractId: contractId, unitId: unitId),
      ),
    ],
    child: BlocListener<EditMemberCubit, EditMemberState>(
      listenWhen: (previous, current) => !previous.removed && current.removed,
      listener: (context, _) => context.pop(true),
      child: _EditMemberView(unitId: unitId),
    ),
  );
}

class _EditMemberView extends StatelessWidget {
  const _EditMemberView({required this.unitId});

  final String unitId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    // The primary's own membership of the unit: its contract's gates, and
    // what the administration restricted for the whole unit or contract.
    final unit = switch (context.watch<ProfileCubit>().state) {
      ProfileLoaded(:final profile) =>
        profile.memberships.where((m) => m.unitId == unitId).firstOrNull,
      _ => null,
    };

    return BlocBuilder<EditMemberCubit, EditMemberState>(
      builder: (context, state) {
        final cubit = context.read<EditMemberCubit>();
        final member = state.member;
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) context.pop(state.changed);
          },
          child: DefaultTabController(
            length: 3,
            child: Scaffold(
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
                            onPressed: () => context.pop(state.changed),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(member.fullName, style: text.titleLarge),
                                Text(
                                  l10n.memberPhoneRole(
                                    formatPhone(member.phone),
                                    memberRoleLabel(l10n, member.role),
                                  ),
                                  style: text.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (member.suspended) ...[
                        const SizedBox(height: 12),
                        Text(
                          member.suspendedByAdministration
                              ? l10n.suspendedByAdministration
                              : l10n.suspended,
                          style: text.bodySmall?.copyWith(color: c.warning),
                        ),
                      ],
                      const SizedBox(height: 12),
                      TabBar(
                        tabs: [
                          Tab(text: l10n.roleLabel),
                          Tab(text: l10n.scheduleLabel),
                          Tab(text: l10n.memberAccesses),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: TabBarView(
                          children: [
                            _RoleTab(state: state),
                            _ScheduleTab(state: state),
                            _AccessesTab(state: state, unit: unit),
                          ],
                        ),
                      ),
                      if (state.failure case final failure?) ...[
                        Text(
                          _failureText(l10n, failure),
                          style: text.bodySmall?.copyWith(color: c.dangerText),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(52),
                              ),
                              onPressed:
                                  state.busy || member.suspendedByAdministration
                                  ? null
                                  : () => cubit.setSuspended(
                                      suspended: !member.suspended,
                                    ),
                              child: Text(
                                member.suspended
                                    ? l10n.reactivateUser
                                    : l10n.suspendUser,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextButton(
                              style: TextButton.styleFrom(
                                minimumSize: const Size.fromHeight(52),
                                foregroundColor: c.dangerText,
                              ),
                              onPressed: state.busy
                                  ? null
                                  : () => _confirmRemove(context, member),
                              child: Text(l10n.removeUser),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmRemove(BuildContext context, UnitMember member) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<EditMemberCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.removeUserTitle(member.fullName)),
        content: Text(l10n.removeUserBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.removeUser),
          ),
        ],
      ),
    );
    if (confirmed ?? false) unawaited(cubit.remove());
  }
}

class _RoleTab extends StatelessWidget {
  const _RoleTab({required this.state});

  final EditMemberState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      children: [
        SegmentedButton<MemberRole>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: MemberRole.secondary,
              label: Text(l10n.roleSecondary),
            ),
            ButtonSegment(
              value: MemberRole.employee,
              label: Text(l10n.roleEmployee),
            ),
          ],
          selected: {state.member.role},
          onSelectionChanged: state.busy
              ? null
              : (roles) => unawaited(
                  context.read<EditMemberCubit>().roleChanged(roles.single),
                ),
        ),
      ],
    );
  }
}

class _ScheduleTab extends StatelessWidget {
  const _ScheduleTab({required this.state});

  final EditMemberState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final cubit = context.read<EditMemberCubit>();
    return ListView(
      children: [
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: false, label: Text(l10n.scheduleAlways)),
            ButtonSegment(value: true, label: Text(l10n.scheduleScheduled)),
          ],
          selected: {state.scheduled},
          onSelectionChanged: state.busy
              ? null
              : (values) =>
                    unawaited(cubit.scheduledChanged(scheduled: values.single)),
        ),
        if (state.scheduled) ...[
          const SizedBox(height: 12),
          WeeklyScheduleEditor(
            windows: state.schedule,
            onChanged: (windows) => unawaited(cubit.scheduleChanged(windows)),
          ),
          if (state.schedule.isEmpty) ...[
            const SizedBox(height: 8),
            Text(
              // The last window removed isn't saved: the old hours hold.
              state.member.scheduled && state.member.schedule.isNotEmpty
                  ? l10n.scheduleEmptyKeepsSaved
                  : l10n.scheduleEmpty,
              style: text.bodySmall,
            ),
          ],
        ],
      ],
    );
  }
}

/// A switch per gate of the contract and one for opening over the internet;
/// the administration's restrictions (on them, or on the whole unit or
/// contract) are shown, not changeable.
class _AccessesTab extends StatelessWidget {
  const _AccessesTab({required this.state, required this.unit});

  final EditMemberState state;

  /// Null while the profile loads.
  final Membership? unit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<EditMemberCubit>();
    switch (state.restrictionsStatus) {
      case RestrictionsStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case RestrictionsStatus.failed:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.accessesError),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => unawaited(cubit.loadRestrictions()),
                child: Text(l10n.retry),
              ),
            ],
          ),
        );
      case RestrictionsStatus.loaded:
        final restrictions = state.restrictions;
        final gates = unit?.gates ?? const <ContractGate>[];
        final forUnit = unit?.servicesRestrictedForUnit ?? const {};
        return ListView(
          children: [
            _SectionTitle(l10n.gatesSection),
            if (gates.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(l10n.noGates),
              ),
            for (final gate in gates)
              _AccessSwitch(
                title: gate.name,
                restrictedBy: gate.restrictedForUnit
                    ? RestrictedBy.administration
                    : restrictions.gates[gate.id],
                busy: state.busy,
                onChanged: (allowed) =>
                    unawaited(cubit.setGateAllowed(gate.id, allowed: allowed)),
              ),
            const SizedBox(height: 16),
            _SectionTitle(l10n.openingSection),
            for (final (service, title) in [
              (OpeningService.bluetooth, l10n.bleOpen),
              (OpeningService.internet, l10n.remoteOpen),
            ])
              _AccessSwitch(
                title: title,
                restrictedBy: forUnit.contains(service)
                    ? RestrictedBy.administration
                    : restrictions.services[service],
                busy: state.busy,
                onChanged: (allowed) => unawaited(
                  cubit.setServiceAllowed(service, allowed: allowed),
                ),
              ),
          ],
        );
    }
  }
}

/// "PUERTAS", "FORMAS DE ABRIR".
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: BlutyColors.of(context).inkMuted,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.6,
      ),
    ),
  );
}

class _AccessSwitch extends StatelessWidget {
  const _AccessSwitch({
    required this.title,
    required this.restrictedBy,
    required this.busy,
    required this.onChanged,
  });

  final String title;
  final RestrictedBy? restrictedBy;
  final bool busy;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final byAdministration = restrictedBy == RestrictedBy.administration;
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: byAdministration ? Text(l10n.restrictedByAdministration) : null,
      value: restrictedBy == null,
      onChanged: byAdministration || busy ? null : onChanged,
    );
  }
}

String _failureText(AppLocalizations l10n, EditMemberFailure failure) =>
    switch (failure) {
      EditMemberFailure.offline => l10n.addOffline,
      EditMemberFailure.limitReached => l10n.addLimitReached,
      EditMemberFailure.invalidSchedule => l10n.addInvalidSchedule,
      EditMemberFailure.setByAdministration => l10n.editSetByAdministration,
      EditMemberFailure.notManageable => l10n.editNotManageable,
      EditMemberFailure.notAllowed => l10n.unitNotAllowed,
      EditMemberFailure.outOfDate => l10n.editOutOfDate,
      EditMemberFailure.notFound => l10n.editNotFound,
      EditMemberFailure.unknown => l10n.editError,
    };
