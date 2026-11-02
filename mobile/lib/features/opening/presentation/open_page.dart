import 'dart:async';

import 'package:bluty/app/router.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/bluetooth_gateway.dart';
import 'package:bluty/features/opening/domain/bluetooth_simulation.dart';
import 'package:bluty/features/opening/domain/open_channel.dart';
import 'package:bluty/features/opening/presentation/bluetooth_readiness_cubit.dart';
import 'package:bluty/features/opening/presentation/open_channel_cubit.dart';
import 'package:bluty/features/sync/domain/sync_validity.dart';
import 'package:bluty/features/sync/presentation/validity_notice.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// "Abrir": where the person is (the active contract and unit), how to talk
/// to the gate (Bluetooth or the internet, kept on the phone) and "Entrar" /
/// "Salir". Read from the phone, so it works offline; with the data expired
/// there's nothing to open over Bluetooth until it updates, while the
/// internet still works (the backend decides with current data).
class OpenPage extends StatelessWidget {
  const OpenPage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<ProfileCubit>()..watch()),
      BlocProvider(create: (_) => getIt<BluetoothReadinessCubit>()),
      BlocProvider(create: (_) => getIt<OpenChannelCubit>()..watch()),
    ],
    child: const _OpenView(),
  );
}

class _OpenView extends StatelessWidget {
  const _OpenView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) => switch (state) {
            ProfileLoaded(:final profile) => ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                Text(l10n.openTitle, style: text.headlineSmall),
                if (profile.activeMembership case final active?)
                  Text(
                    '${active.contractName} · ${active.unitLabel}',
                    style: text.bodySmall,
                  ),
                const SizedBox(height: 16),
                // First of all: the person must see it before trying.
                ValidityNotice.warning(
                  validity: profile.validity,
                  onUpdate: context.read<ProfileCubit>().refresh,
                ),
                // A dev tool, above the way to open: hard to forget it's on.
                if (getIt<BluetoothSimulation>().available) ...[
                  const _SimulationSwitch(),
                  const SizedBox(height: 16),
                ],
                BlocBuilder<OpenChannelCubit, OpenChannel>(
                  builder: (context, channel) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SegmentedButton<OpenChannel>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                            value: OpenChannel.bluetooth,
                            icon: const Icon(Icons.bluetooth_rounded),
                            label: Text(l10n.channelBluetooth),
                          ),
                          ButtonSegment(
                            value: OpenChannel.internet,
                            icon: const Icon(Icons.wifi_rounded),
                            label: Text(l10n.channelInternet),
                          ),
                        ],
                        selected: {channel},
                        onSelectionChanged: (chosen) => unawaited(
                          context.read<OpenChannelCubit>().choose(
                            chosen.single,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _DirectionCards(
                        validity: profile.validity,
                        channel: channel,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ProfileFailed() => Center(child: Text(l10n.profileError)),
            _ => const Center(child: CircularProgressIndicator()),
          },
        ),
      ),
    );
  }
}

/// Dev only: the opening flow with simulated controllers (the synced ones,
/// with their keys) instead of the phone's Bluetooth.
class _SimulationSwitch extends StatefulWidget {
  const _SimulationSwitch();

  @override
  State<_SimulationSwitch> createState() => _SimulationSwitchState();
}

class _SimulationSwitchState extends State<_SimulationSwitch> {
  final BluetoothSimulation _simulation = getIt<BluetoothSimulation>();
  late final Stream<bool> _on = _simulation.watch();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    return StreamBuilder<bool>(
      stream: _on,
      // A ListTile paints its shape on the nearest Material: without its own,
      // that's the Scaffold's, outside the list, and the border wouldn't
      // scroll with the page.
      builder: (context, on) => Material(
        type: MaterialType.transparency,
        child: SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            side: BorderSide(color: c.line),
            borderRadius: BorderRadius.circular(16),
          ),
          secondary: const Icon(Icons.developer_mode_rounded),
          title: Text(l10n.simulateControllers),
          subtitle: Text(l10n.simulateControllersHint),
          value: on.data ?? false,
          onChanged: on.hasData
              ? (value) => unawaited(_simulation.setEnabled(on: value))
              : null,
        ),
      ),
    );
  }
}

/// "Entrar" and "Salir": over Bluetooth, usable while the data is valid;
/// over the internet, always. Kept current while shown: redrawn when the
/// data expires and when the app comes back.
class _DirectionCards extends StatefulWidget {
  const _DirectionCards({required this.validity, required this.channel});

  final SyncValidity validity;
  final OpenChannel channel;

  @override
  State<_DirectionCards> createState() => _DirectionCardsState();
}

class _DirectionCardsState extends State<_DirectionCards> {
  late final AppLifecycleListener _lifecycle;
  Timer? _expiry;

  /// One opening at a time: a second tap meanwhile does nothing.
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    _schedule();
  }

  @override
  void didUpdateWidget(_DirectionCards oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.validity != widget.validity) _schedule();
  }

  @override
  void dispose() {
    _expiry?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  /// Redrawn a second after `validUntil`, to be past it.
  void _schedule() {
    _expiry?.cancel();
    final left = widget.validity.validUntil.difference(DateTime.now());
    if (left.isNegative) return;
    _expiry = Timer(left + const Duration(seconds: 1), _refresh);
  }

  /// "Entrar" / "Salir" over the internet: the contract's gates. Over
  /// Bluetooth, it must be ready first ("Activa el Bluetooth" otherwise);
  /// then the search for the accesses nearby.
  Future<void> _open(OpenDirection direction) async {
    if (_opening) return;
    if (widget.channel == OpenChannel.internet) {
      // Not awaited, like the search: an opening ends with a `go`.
      unawaited(RemoteGatesRoute(direction: direction).push<void>(context));
      return;
    }
    _opening = true;
    try {
      final readiness = context.read<BluetoothReadinessCubit>();
      if (await readiness.check() != RadioState.ready) {
        if (!mounted) return;
        final ready = await BluetoothNeededRoute(direction: direction)
            .push<bool>(context);
        if (ready != true || !mounted) return;
      } else if (!mounted) {
        return;
      }
      // Not awaited: the opening ends with a `go` home ("Listo", "Volver al
      // inicio"), so this push never completes and would keep the cards
      // locked.
      unawaited(ScanRoute(direction: direction).push<void>(context));
    } finally {
      _opening = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final internet = widget.channel == OpenChannel.internet;
    final usable = internet || widget.validity.isValidAt(DateTime.now());
    final hint = internet ? l10n.openInternetHint : l10n.openSearchHint;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DirectionCard(
          title: l10n.openEnter,
          icon: Icons.login_rounded,
          usable: usable,
          hint: hint,
          emphasized: true,
          onTap: () => unawaited(_open(OpenDirection.entry)),
        ),
        const SizedBox(height: 14),
        _DirectionCard(
          title: l10n.openLeave,
          icon: Icons.logout_rounded,
          usable: usable,
          hint: hint,
          emphasized: false,
          onTap: () => unawaited(_open(OpenDirection.exit)),
        ),
      ],
    );
  }
}

/// "Entrar" stands out (a gradient); "Salir" is a plain card. Greyed out when
/// not [usable].
class _DirectionCard extends StatelessWidget {
  const _DirectionCard({
    required this.title,
    required this.icon,
    required this.usable,
    required this.hint,
    required this.emphasized,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool usable;

  /// Under the title while [usable].
  final String hint;
  final bool emphasized;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    final onGradient = usable && emphasized;
    final ink = !usable
        ? c.inkMuted
        : onGradient
        ? c.onHero
        : c.ink;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: usable ? onTap : null,
        child: Ink(
          height: 172,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: !usable
                ? c.surfaceAlt
                : onGradient
                ? null
                : c.surface,
            gradient: onGradient
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [c.heroTop, c.heroBottom],
                  )
                : null,
            border: usable && !emphasized ? Border.all(color: c.line) : null,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (usable)
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: onGradient ? c.surface : c.primarySoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: c.primaryText),
                ),
              const Spacer(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: text.headlineSmall?.copyWith(
                            color: ink,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          usable ? hint : l10n.openUnavailable,
                          style: text.bodySmall?.copyWith(
                            color: onGradient ? c.onHeroSoft : c.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (usable)
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: onGradient ? c.onHero : c.primaryText,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
