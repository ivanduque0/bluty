import 'dart:async';

import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:bluty/features/unit/domain/unit_access.dart';
import 'package:bluty/features/unit/domain/unit_failure.dart';
import 'package:bluty/features/unit/presentation/unit_accesses_cubit.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// "Registro de accesos" in "Mi unidad": the unit's access log, by day,
/// newest first.
/// Expects a [UnitAccessesCubit] (started) and a [ProfileCubit] above.
class UnitAccessesTab extends StatefulWidget {
  const UnitAccessesTab({required this.unitId, super.key});

  final String unitId;

  @override
  State<UnitAccessesTab> createState() => _UnitAccessesTabState();
}

class _UnitAccessesTabState extends State<UnitAccessesTab> {
  final _search = TextEditingController();
  Timer? _searchSoon;

  @override
  void dispose() {
    _searchSoon?.cancel();
    _search.dispose();
    super.dispose();
  }

  /// Searched after a pause in typing, not on every key.
  void _searchChanged(String text) {
    _searchSoon?.cancel();
    final cubit = context.read<UnitAccessesCubit>();
    _searchSoon = Timer(
      const Duration(milliseconds: 400),
      () => unawaited(cubit.searchChanged(text)),
    );
  }

  Future<void> _openFilters(
    AccessFilters current,
    List<ContractGate> gates,
  ) async {
    final cubit = context.read<UnitAccessesCubit>();
    final filters = await showModalBottomSheet<AccessFilters>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _FiltersSheet(initial: current, gates: gates),
    );
    if (filters != null) await cubit.applyFilters(filters);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final gates = switch (context.watch<ProfileCubit>().state) {
      ProfileLoaded(:final profile) =>
        profile.memberships
                .where((m) => m.unitId == widget.unitId)
                .firstOrNull
                ?.gates ??
            const <ContractGate>[],
      _ => const <ContractGate>[],
    };

    return BlocConsumer<UnitAccessesCubit, UnitAccessesState>(
      listenWhen: (previous, current) =>
          !previous.refreshFailed && current.refreshFailed,
      listener: (context, _) =>
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.accessesRefreshError))),
      builder: (context, state) {
        final filterButton = IconButton.outlined(
          tooltip: l10n.filterAccesses,
          icon: const Icon(Icons.tune_rounded),
          onPressed: () => unawaited(_openFilters(state.filters, gates)),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    // What the backend searches by.
                    maxLength: 60,
                    decoration: InputDecoration(
                      hintText: l10n.searchNameOrPhone,
                      prefixIcon: const Icon(Icons.search_rounded),
                      counterText: '',
                    ),
                    onChanged: _searchChanged,
                  ),
                ),
                const SizedBox(width: 8),
                if (state.filters.narrowed)
                  Badge(smallSize: 10, child: filterButton)
                else
                  filterButton,
              ],
            ),
            const SizedBox(height: 12),
            Expanded(child: _body(context, state)),
          ],
        );
      },
    );
  }

  Widget _body(BuildContext context, UnitAccessesState state) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<UnitAccessesCubit>();
    switch (state.status) {
      case AccessesStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case AccessesStatus.failed:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(switch (state.failure) {
                UnitFailure.offline => l10n.unitOffline,
                UnitFailure.notAllowed => l10n.unitNotAllowed,
                _ => l10n.unitError,
              }, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => unawaited(cubit.retry()),
                child: Text(l10n.retry),
              ),
            ],
          ),
        );
      case AccessesStatus.loaded:
        final days = _byDay(state.items);
        return RefreshIndicator(
          onRefresh: cubit.refresh,
          child: days.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 48),
                    Text(
                      state.filters.narrowed || state.filters.search.isNotEmpty
                          ? l10n.noAccessesFiltered
                          : l10n.noAccesses,
                      textAlign: TextAlign.center,
                    ),
                  ],
                )
              : ListView.builder(
                  // Pullable even when it fits the screen.
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 24),
                  itemCount: days.length + 1,
                  itemBuilder: (context, index) => index < days.length
                      ? _Day(day: days[index].$1, accesses: days[index].$2)
                      : _footer(context, state),
                ),
        );
    }
  }

  /// After the last day: more as it comes into view, or why it failed.
  Widget _footer(BuildContext context, UnitAccessesState state) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<UnitAccessesCubit>();
    if (state.moreFailed) {
      return Column(
        children: [
          Text(l10n.accessesMoreError),
          TextButton(
            onPressed: () => unawaited(cubit.loadMore()),
            child: Text(l10n.retry),
          ),
        ],
      );
    }
    if (state.loadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    if (state.nextCursor == null) return const SizedBox.shrink();
    // Keyed by what's loaded: once a page arrives and it's still in view,
    // it asks for the next one.
    return _LoadMore(key: ValueKey(state.items.length));
  }
}

/// The accesses by local day, keeping their order (newest first).
List<(DateTime, List<UnitAccess>)> _byDay(List<UnitAccess> accesses) {
  final days = <(DateTime, List<UnitAccess>)>[];
  for (final access in accesses) {
    final at = access.occurredAt.toLocal();
    final day = DateTime(at.year, at.month, at.day);
    if (days.isEmpty || days.last.$1 != day) days.add((day, []));
    days.last.$2.add(access);
  }
  return days;
}

/// 0 for today, 1 for yesterday, and so on.
int _daysAgo(DateTime day) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return DateTime.utc(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime.utc(day.year, day.month, day.day)).inDays;
}

/// Asks for the next page as soon as it's built, i.e. scrolled into view.
class _LoadMore extends StatefulWidget {
  const _LoadMore({super.key});

  @override
  State<_LoadMore> createState() => _LoadMoreState();
}

class _LoadMoreState extends State<_LoadMore> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(context.read<UnitAccessesCubit>().loadMore());
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox(height: 1);
}

/// "HOY" / "AYER" / the date, and that day's accesses.
class _Day extends StatelessWidget {
  const _Day({required this.day, required this.accesses});

  final DateTime day;
  final List<UnitAccess> accesses;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    final label = switch (_daysAgo(day)) {
      0 => l10n.dayToday,
      1 => l10n.dayYesterday,
      _ => l10n.dayHeader(day),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
          child: Text(
            label.toUpperCase(),
            style: text.labelSmall?.copyWith(
              color: c.inkMuted,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.6,
            ),
          ),
        ),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (index, access) in accesses.indexed) ...[
                if (index > 0) const Divider(height: 1),
                _AccessRow(access: access),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _AccessRow extends StatelessWidget {
  const _AccessRow({required this.access});

  final UnitAccess access;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    final refused = _refused(access);
    final channel = _channelLabel(l10n, access.channel);

    return InkWell(
      onTap: () => unawaited(
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (_) => _AccessDetail(access: access),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            _AccessIcon(access: access, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(access.personName, style: text.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    _summary(l10n, access),
                    style: text.bodySmall?.copyWith(
                      color: refused ? c.dangerText : null,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  l10n.accessTime(access.occurredAt.toLocal()),
                  style: text.labelLarge,
                ),
                if (channel != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    channel,
                    style: text.labelSmall?.copyWith(
                      color: _channelColor(c, access.channel),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Opened: "Entrada · Portón vehicular". Refused: "Denegado · fuera de su
/// horario" (or the gate, when the reason isn't known).
String _summary(AppLocalizations l10n, UnitAccess access) {
  if (_refused(access)) {
    final reason = _reasonLabel(l10n, access.reason);
    final detail = reason == null
        ? access.gateName
        : reason.substring(0, 1).toLowerCase() + reason.substring(1);
    return '${_resultLabel(l10n, access.result)} · $detail';
  }
  final direction = _directionLabel(l10n, access.direction);
  return direction == null
      ? access.gateName
      : '$direction · ${access.gateName}';
}

bool _refused(UnitAccess access) =>
    access.result == AccessResult.denied ||
    access.result == AccessResult.failed;

String _resultLabel(AppLocalizations l10n, AccessResult result) =>
    switch (result) {
      AccessResult.granted => l10n.accessGranted,
      AccessResult.denied => l10n.accessDenied,
      AccessResult.failed => l10n.accessFailed,
      AccessResult.unknown => l10n.accessUnknown,
    };

String? _directionLabel(AppLocalizations l10n, AccessDirection? direction) =>
    switch (direction) {
      AccessDirection.entry => l10n.directionEntry,
      AccessDirection.exit => l10n.directionExit,
      null => null,
    };

String? _channelLabel(AppLocalizations l10n, AccessChannel channel) =>
    switch (channel) {
      AccessChannel.bluetooth => l10n.channelBluetooth,
      AccessChannel.internet => l10n.channelInternet,
      AccessChannel.unknown => null,
    };

Color _channelColor(BlutyColors c, AccessChannel channel) =>
    channel == AccessChannel.internet ? c.internet : c.primaryText;

String? _reasonLabel(AppLocalizations l10n, AccessReason? reason) =>
    switch (reason) {
      AccessReason.gateNotInContract => l10n.reasonGateNotInContract,
      AccessReason.membershipDeleted => l10n.reasonMembershipDeleted,
      AccessReason.membershipSuspended => l10n.reasonMembershipSuspended,
      AccessReason.membershipNotYetValid => l10n.reasonMembershipNotYetValid,
      AccessReason.membershipExpired => l10n.reasonMembershipExpired,
      AccessReason.invalidChannel => l10n.reasonInvalidChannel,
      AccessReason.serviceRestricted => l10n.reasonServiceRestricted,
      AccessReason.gateRestricted => l10n.reasonGateRestricted,
      AccessReason.invalidRole => l10n.reasonInvalidRole,
      AccessReason.invalidScheduleMode => l10n.reasonInvalidScheduleMode,
      AccessReason.outsideSchedule => l10n.reasonOutsideSchedule,
      AccessReason.syncExpired => l10n.reasonSyncExpired,
      AccessReason.bluetoothFailed => l10n.reasonBluetoothFailed,
      AccessReason.controllerRejected => l10n.reasonControllerRejected,
      AccessReason.timeout => l10n.reasonTimeout,
      AccessReason.unknownTimeZone => l10n.reasonUnknownTimeZone,
      AccessReason.notInSyncedData => l10n.reasonNotInSyncedData,
      AccessReason.missingKey => l10n.reasonMissingKey,
      AccessReason.invalidKey => l10n.reasonInvalidKey,
      AccessReason.actuatorUnreachable => l10n.reasonActuatorUnreachable,
      AccessReason.actuatorRejected => l10n.reasonActuatorRejected,
      null => null,
    };

/// Red when refused; otherwise by how it was opened.
class _AccessIcon extends StatelessWidget {
  const _AccessIcon({required this.access, required this.size});

  final UnitAccess access;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = BlutyColors.of(context);
    final (icon, color, background) = _refused(access)
        ? (Icons.block_rounded, c.danger, c.dangerSoft)
        : access.channel == AccessChannel.internet
        ? (Icons.language_rounded, c.internet, c.internetSoft)
        : (Icons.bluetooth_rounded, c.primaryText, c.primarySoft);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.35),
      ),
      child: Icon(icon, color: color, size: size / 2),
    );
  }
}

/// One access: what happened, and who, where, which way, how and when.
class _AccessDetail extends StatelessWidget {
  const _AccessDetail({required this.access});

  final UnitAccess access;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    final at = access.occurredAt.toLocal();
    final day = DateTime(at.year, at.month, at.day);
    final reason = _reasonLabel(l10n, access.reason);
    final channel = _channelLabel(l10n, access.channel);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _AccessIcon(access: access, size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _resultLabel(l10n, access.result),
                        style: text.titleMedium,
                      ),
                      if (reason != null)
                        Text(
                          reason,
                          style: text.bodySmall?.copyWith(color: c.dangerText),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.surfaceAlt,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  for (final (label, value, color) in [
                    (l10n.detailPerson, access.personName, null),
                    (l10n.phoneLabel, formatPhone(access.phone), null),
                    (l10n.gateLabel, access.gateName, null),
                    (
                      l10n.directionLabel,
                      _directionLabel(l10n, access.direction) ?? '—',
                      null,
                    ),
                    (
                      l10n.detailChannel,
                      channel ?? '—',
                      channel == null ? null : _channelColor(c, access.channel),
                    ),
                    (
                      l10n.detailWhen,
                      switch (_daysAgo(day)) {
                        0 => l10n.accessWhenToday(at),
                        1 => l10n.accessWhenYesterday(at),
                        _ => l10n.accessWhen(at, at),
                      },
                      null,
                    ),
                  ])
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Text(
                            label,
                            style: text.bodyMedium?.copyWith(color: c.inkSoft),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              value,
                              textAlign: TextAlign.end,
                              style: text.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: color,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.close),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Filtrar accesos": pops the filters chosen, or nothing if dismissed.
class _FiltersSheet extends StatefulWidget {
  const _FiltersSheet({required this.initial, required this.gates});

  final AccessFilters initial;
  final List<ContractGate> gates;

  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  /// A gate no longer in the contract is dropped: the list shows all of
  /// them, and applying keeps it so.
  late AccessFilters _draft =
      widget.gates.any((gate) => gate.id == widget.initial.gateId)
      ? widget.initial
      : widget.initial.copyWith(gateId: null);

  Future<void> _pickDay({required bool from}) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final current = from ? _draft.fromDay : _draft.toDay;
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? today,
      firstDate: DateTime(2020),
      lastDate: today,
    );
    if (picked == null || !mounted) return;
    var fromDay = from ? picked : _draft.fromDay;
    var toDay = from ? _draft.toDay : picked;
    // Picked the other way round: still the days between them.
    if (fromDay != null && toDay != null && fromDay.isAfter(toDay)) {
      (fromDay, toDay) = (toDay, fromDay);
    }
    setState(() => _draft = _draft.copyWith(fromDay: fromDay, toDay: toDay));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    final label = text.labelMedium?.copyWith(color: c.inkSoft);

    Widget dateField({required bool from}) {
      final day = from ? _draft.fromDay : _draft.toDay;
      return Expanded(
        child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            alignment: Alignment.centerLeft,
          ),
          icon: const Icon(Icons.calendar_today_rounded, size: 18),
          label: Text(
            day != null
                ? l10n.accessDate(day)
                : from
                ? l10n.scheduleFrom
                : l10n.scheduleTo,
          ),
          onPressed: () => unawaited(_pickDay(from: from)),
        ),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(l10n.filterAccesses, style: text.titleLarge),
                ),
                TextButton(
                  onPressed: () =>
                      setState(() => _draft = const AccessFilters()),
                  child: Text(l10n.clearFilters),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(l10n.datesLabel, style: label),
            const SizedBox(height: 8),
            Row(
              children: [
                dateField(from: true),
                const SizedBox(width: 10),
                dateField(from: false),
              ],
            ),
            const SizedBox(height: 16),
            Text(l10n.directionLabel, style: label),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final (direction, name) in [
                  (null, l10n.directionAll),
                  (AccessDirection.entry, l10n.directionEntries),
                  (AccessDirection.exit, l10n.directionExits),
                ])
                  ChoiceChip(
                    label: Text(name),
                    selected: _draft.direction == direction,
                    onSelected: (_) => setState(
                      () => _draft = _draft.copyWith(direction: direction),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(l10n.resultLabel, style: label),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final (result, name) in [
                  (null, l10n.resultAll),
                  (AccessResult.granted, l10n.resultGranted),
                  (AccessResult.denied, l10n.resultDenied),
                  (AccessResult.failed, l10n.resultFailed),
                ])
                  ChoiceChip(
                    label: Text(name),
                    selected: _draft.result == result,
                    onSelected: (_) => setState(
                      () => _draft = _draft.copyWith(result: result),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(l10n.gateLabel, style: label),
            const SizedBox(height: 8),
            DropdownButtonFormField<String?>(
              initialValue: _draft.gateId,
              key: ValueKey(_draft.gateId),
              items: [
                DropdownMenuItem(child: Text(l10n.allGates)),
                for (final gate in widget.gates)
                  DropdownMenuItem(value: gate.id, child: Text(gate.name)),
              ],
              onChanged: (gateId) =>
                  setState(() => _draft = _draft.copyWith(gateId: gateId)),
            ),
            const SizedBox(height: 24),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: () => Navigator.of(context).pop(_draft),
              child: Text(l10n.applyFilters),
            ),
          ],
        ),
      ),
    );
  }
}
