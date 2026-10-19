import 'dart:async';

import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:bluty/core/widgets/phone_field.dart';
import 'package:bluty/features/auth/domain/phone_country.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:bluty/features/unit/domain/add_member_failure.dart';
import 'package:bluty/features/unit/domain/unit_member.dart';
import 'package:bluty/features/unit/presentation/add_member_cubit.dart';
import 'package:bluty/features/unit/presentation/weekly_schedule_editor.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// "Agregar usuario": a secondary member or an employee for the unit. Pops
/// `true` once added, so "Mi unidad" reloads.
class AddMemberPage extends StatelessWidget {
  const AddMemberPage({
    required this.contractId,
    required this.unitId,
    required this.members,
    super.key,
  });

  final String contractId;
  final String unitId;

  /// The unit's members, to count the slots used per role; null when opened
  /// without them (e.g. by its address): the slots aren't shown, the backend
  /// still checks them.
  final List<UnitMember>? members;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<ProfileCubit>()..watch()),
      BlocProvider(
        create: (_) =>
            getIt<AddMemberCubit>()
              ..start(contractId: contractId, unitId: unitId),
      ),
    ],
    child: BlocListener<AddMemberCubit, AddMemberState>(
      listenWhen: (previous, current) => !previous.added && current.added,
      listener: (context, _) => context.pop(true),
      child: _AddMemberView(unitId: unitId, members: members),
    ),
  );
}

class _AddMemberView extends StatefulWidget {
  const _AddMemberView({required this.unitId, required this.members});

  final String unitId;
  final List<UnitMember>? members;

  @override
  State<_AddMemberView> createState() => _AddMemberViewState();
}

class _AddMemberViewState extends State<_AddMemberView> {
  final _phone = TextEditingController();
  PhoneCountry _country = PhoneCountry.fallback;
  Timer? _lookUpSoon;

  /// The number as last typed (E.164): a keystroke that leaves it the same
  /// (a space, a digit deleted and typed again) doesn't look it up again.
  String _typed = '';

  @override
  void dispose() {
    _lookUpSoon?.cancel();
    _phone.dispose();
    super.dispose();
  }

  /// Looked up once the number looks complete, after a pause in typing: the
  /// backend allows 20 look-ups an hour.
  void _phoneChanged(String typed) {
    final e164 = _country.toE164(typed);
    if (e164 == _typed) return;
    _typed = e164;
    final cubit = context.read<AddMemberCubit>()..phoneEdited();
    _lookUpSoon?.cancel();
    // Digits after the country code. A Venezuelan mobile has 10 (412 123
    // 4567, without the 0); elsewhere 7 is the shortest a phone can be.
    final national = e164.length - 1 - _country.dialCode.length;
    if (national < (_country.isoCode == 'VE' ? 10 : 7)) return;
    _lookUpSoon = Timer(
      const Duration(milliseconds: 700),
      () => unawaited(cubit.lookUp(e164)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    final membership = switch (context.watch<ProfileCubit>().state) {
      ProfileLoaded(:final profile) =>
        profile.memberships.where((m) => m.unitId == widget.unitId).firstOrNull,
      _ => null,
    };

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<AddMemberCubit, AddMemberState>(
          builder: (context, state) {
            final cubit = context.read<AddMemberCubit>();
            final slots = _slots(membership?.limits, state.role);
            return Padding(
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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.addUser, style: text.titleLarge),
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
                  const SizedBox(height: 20),
                  Expanded(
                    child: ListView(
                      children: [
                        Text(l10n.phoneLabel, style: text.labelMedium),
                        const SizedBox(height: 8),
                        PhoneField(
                          controller: _phone,
                          country: _country,
                          onCountryChanged: (country) {
                            setState(() => _country = country);
                            _phoneChanged(_phone.text);
                          },
                          enabled: !state.submitting,
                          onChanged: _phoneChanged,
                          onSubmitted: (typed) =>
                              unawaited(cubit.lookUp(_country.toE164(typed))),
                        ),
                        const SizedBox(height: 12),
                        _LookupResult(state: state),
                        const SizedBox(height: 20),
                        Text(l10n.roleLabel, style: text.labelMedium),
                        const SizedBox(height: 8),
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
                          selected: {state.role},
                          onSelectionChanged: (roles) =>
                              cubit.roleChanged(roles.single),
                        ),
                        const SizedBox(height: 20),
                        Text(l10n.scheduleLabel, style: text.labelMedium),
                        const SizedBox(height: 8),
                        SegmentedButton<bool>(
                          showSelectedIcon: false,
                          segments: [
                            ButtonSegment(
                              value: false,
                              label: Text(l10n.scheduleAlways),
                            ),
                            ButtonSegment(
                              value: true,
                              label: Text(l10n.scheduleScheduled),
                            ),
                          ],
                          selected: {state.scheduled},
                          onSelectionChanged: (values) =>
                              cubit.scheduledChanged(scheduled: values.single),
                        ),
                        if (state.scheduled) ...[
                          const SizedBox(height: 12),
                          WeeklyScheduleEditor(
                            windows: state.schedule,
                            onChanged: cubit.scheduleChanged,
                          ),
                          if (state.schedule.isEmpty) ...[
                            const SizedBox(height: 8),
                            Text(l10n.scheduleEmpty, style: text.bodySmall),
                          ],
                        ],
                        if (slots case (final left, final max)) ...[
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: 16,
                                color: left > 0 ? c.inkMuted : c.warning,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  state.role == MemberRole.employee
                                      ? l10n.slotsEmployee(left, max)
                                      : l10n.slotsSecondary(left, max),
                                  style: text.bodySmall?.copyWith(
                                    color: left > 0 ? null : c.warning,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (state.failure != null) ...[
                    Text(
                      _failureText(l10n, state.failure!),
                      style: text.bodySmall?.copyWith(color: c.dangerText),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                  ],
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                    ),
                    onPressed: state.canSubmit(slotsLeft: slots?.$1)
                        ? () => cubit.submit(slotsLeft: slots?.$1)
                        : null,
                    child: state.submitting
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.addToUnit),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// (left, max) for [role]; null while the limits aren't known.
  (int, int)? _slots(MemberLimits? limits, MemberRole role) {
    final members = widget.members;
    if (limits == null || members == null) return null;
    final max = role == MemberRole.employee
        ? limits.employee
        : limits.secondary;
    // Suspended members count, as in the backend.
    final used = members.where((m) => m.role == role).length;
    return ((max - used).clamp(0, max), max);
  }
}

/// Under the phone: who it is, that they're new (and their name), or why the
/// look-up failed.
class _LookupResult extends StatelessWidget {
  const _LookupResult({required this.state});

  final AddMemberState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    final lookup = state.lookup;
    final name = lookup?.existingName;

    return switch (state.lookupStatus) {
      LookupStatus.idle => const SizedBox.shrink(),
      LookupStatus.searching => const LinearProgressIndicator(),
      LookupStatus.failed => Text(
        _failureText(l10n, state.lookupFailure ?? AddMemberFailure.unknown),
        style: text.bodySmall?.copyWith(color: c.dangerText),
      ),
      LookupStatus.found when lookup != null && lookup.alreadyInUnit => Text(
        l10n.lookupAlreadyInUnit,
        style: text.bodySmall?.copyWith(color: c.warning),
      ),
      LookupStatus.found when name != null => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.primarySoft,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: c.surface,
              child: Text(
                initialsOf(name),
                style: text.labelLarge?.copyWith(color: c.primaryText),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: text.titleSmall),
                  Text(l10n.lookupExisting, style: text.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
      LookupStatus.found => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.lookupNew, style: text.bodySmall),
          const SizedBox(height: 8),
          TextField(
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(hintText: l10n.fullNameLabel),
            onChanged: context.read<AddMemberCubit>().nameChanged,
          ),
        ],
      ),
    };
  }
}

String _failureText(AppLocalizations l10n, AddMemberFailure failure) =>
    switch (failure) {
      AddMemberFailure.offline => l10n.addOffline,
      AddMemberFailure.limitReached => l10n.addLimitReached,
      AddMemberFailure.alreadyInUnit => l10n.lookupAlreadyInUnit,
      AddMemberFailure.invalidPhone => l10n.addInvalidPhone,
      AddMemberFailure.fullNameRequired => l10n.addFullNameRequired,
      AddMemberFailure.invalidSchedule => l10n.addInvalidSchedule,
      AddMemberFailure.tooManyLookups => l10n.addTooManyLookups,
      AddMemberFailure.notAllowed => l10n.unitNotAllowed,
      AddMemberFailure.unknown => l10n.addError,
    };
