import 'dart:async';

import 'package:bluty/app/router.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:bluty/features/opening/domain/access_decision.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/nearby_accesses.dart';
import 'package:bluty/features/opening/presentation/denial_text.dart';
import 'package:bluty/features/opening/presentation/opening_cubit.dart';
import 'package:bluty/features/opening/presentation/scan_cubit.dart';
import 'package:bluty/features/opening/presentation/waves.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Searching for the accesses nearby (frame 07), the ones found (frame 08)
/// or none (frame 09), for "Entrar" or "Salir".
class ScanPage extends StatelessWidget {
  const ScanPage({required this.direction, super.key});

  final OpenDirection direction;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final cubit = getIt<ScanCubit>();
      unawaited(cubit.start());
      return cubit;
    },
    child: _ScanView(direction: direction),
  );
}

class _ScanView extends StatelessWidget {
  const _ScanView({required this.direction});

  final OpenDirection direction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<ScanCubit, ScanState>(
          builder: (context, state) {
            final found = state.phase == ScanPhase.found;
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
                            Text(
                              direction == OpenDirection.entry
                                  ? l10n.openEnter
                                  : l10n.openLeave,
                              style: text.titleLarge,
                            ),
                            Text(
                              found
                                  ? l10n.scanFound(openableCount(state.nearby))
                                  : l10n.byBluetooth,
                              style: text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (found)
                        IconButton.outlined(
                          tooltip: l10n.scanSearchAgain,
                          icon: const Icon(Icons.refresh_rounded),
                          onPressed: () =>
                              unawaited(context.read<ScanCubit>().start()),
                        ),
                    ],
                  ),
                  Expanded(
                    child: switch (state.phase) {
                      ScanPhase.scanning => const _Searching(),
                      ScanPhase.found => _Found(
                        nearby: state.nearby,
                        direction: direction,
                      ),
                      ScanPhase.none => const _NoneNearby(),
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Frame 07.
class _Searching extends StatelessWidget {
  const _Searching();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(),
        const Center(child: _Radar()),
        const SizedBox(height: 32),
        Text(
          l10n.scanSearching,
          style: text.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          l10n.scanGetCloser,
          style: text.bodyMedium?.copyWith(color: c.inkSoft),
          textAlign: TextAlign.center,
        ),
        const Spacer(),
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: () => context.pop(),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}

/// The Bluetooth circle sending out green waves while it searches: the rings
/// are the waves. When the phone asks for less motion, the design's still
/// rings instead.
class _Radar extends StatefulWidget {
  const _Radar();

  static const size = 260.0;
  static const core = 68.0;

  @override
  State<_Radar> createState() => _RadarState();
}

class _RadarState extends State<_Radar> with SingleTickerProviderStateMixin {
  late final AnimationController _waves = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _waves.stop();
    } else if (!_waves.isAnimating) {
      _waves.repeat();
    }
  }

  @override
  void dispose() {
    _waves.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = BlutyColors.of(context);

    Widget ring(double size, Color color) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );

    return SizedBox.square(
      dimension: _Radar.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (MediaQuery.disableAnimationsOf(context))
            Stack(
              key: const ValueKey('still-rings'),
              alignment: Alignment.center,
              children: [
                ring(_Radar.size, c.primarySoft.withValues(alpha: 0.5)),
                ring(190, c.primarySoft),
                ring(120, c.primary.withValues(alpha: 0.2)),
              ],
            )
          else
            AnimatedBuilder(
              animation: _waves,
              builder: (context, _) => CustomPaint(
                size: const Size.square(_Radar.size),
                painter: WavesPainter(
                  progress: _waves.value,
                  color: c.primary,
                  from: _Radar.core / 2,
                  count: 3,
                ),
              ),
            ),
          Container(
            width: _Radar.core,
            height: _Radar.core,
            decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
            child: Icon(Icons.bluetooth_rounded, size: 32, color: c.onHero),
          ),
        ],
      ),
    );
  }
}

/// Frame 08.
class _Found extends StatefulWidget {
  const _Found({required this.nearby, required this.direction});

  final List<NearbyController> nearby;
  final OpenDirection direction;

  @override
  State<_Found> createState() => _FoundState();
}

class _FoundState extends State<_Found> {
  /// One opening at a time: a second tap meanwhile does nothing.
  bool _opening = false;

  /// Opens (or explains) [request]; back here, the gates are checked again:
  /// a window may have started, a sync may have run.
  Future<void> _open(OpeningRequest request) async {
    if (_opening) return;
    _opening = true;
    try {
      await OpeningRoute($extra: request).push<void>(context);
    } finally {
      _opening = false;
    }
    if (mounted) await context.read<ScanCubit>().reevaluate();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(top: 18),
            children: [
              for (final controller in widget.nearby) ...[
                _ControllerCard(
                  controller: controller,
                  direction: widget.direction,
                  onOpen: (request) => unawaited(_open(request)),
                ),
                const SizedBox(height: 14),
              ],
            ],
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.info_outline_rounded, size: 16, color: c.inkMuted),
            const SizedBox(width: 6),
            Text(
              l10n.scanOnlyDetected,
              style: text.bodySmall?.copyWith(color: c.inkMuted),
            ),
          ],
        ),
      ],
    );
  }
}

class _ControllerCard extends StatelessWidget {
  const _ControllerCard({
    required this.controller,
    required this.direction,
    required this.onOpen,
  });

  final NearbyController controller;
  final OpenDirection direction;
  final void Function(OpeningRequest request) onOpen;

  OpeningRequest _request(NearbyGate gate, {bool explainOnly = false}) =>
      OpeningRequest(
        controllerId: controller.controllerId,
        deviceId: controller.deviceId,
        controllerName: controller.name,
        contractName: controller.contractName,
        gateId: gate.gateId,
        gateName: gate.name,
        membershipId: gate.membershipId,
        direction: direction,
        explainOnly: explainOnly,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    final signal = switch (controller.signal) {
      Signal.strong => l10n.signalStrong,
      Signal.medium => l10n.signalMedium,
      Signal.weak => l10n.signalWeak,
      null => null,
    };

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: switch (controller.signal) {
                      Signal.strong => c.primary,
                      Signal.medium => c.warning,
                      Signal.weak || null => c.inkMuted,
                    },
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.name ?? controller.contractName,
                        style: text.titleSmall,
                      ),
                      Text(
                        [controller.contractName, ?signal].join(' · '),
                        style: text.bodySmall?.copyWith(color: c.inkMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          for (final gate in controller.gates) ...[
            Divider(height: 1, color: c.line),
            _GateRow(
              gate: gate,
              direction: direction,
              onOpen: () => onOpen(_request(gate)),
              onExplain: () => onOpen(_request(gate, explainOnly: true)),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Abrir" opens it; a locked one, touched, says why (frames 13, 21, 22).
class _GateRow extends StatelessWidget {
  const _GateRow({
    required this.gate,
    required this.direction,
    required this.onOpen,
    required this.onExplain,
  });

  final NearbyGate gate;
  final OpenDirection direction;
  final VoidCallback onOpen;
  final VoidCallback onExplain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    final decision = gate.decision;
    final granted = decision is AccessGranted;

    return InkWell(
      onTap: granted ? null : onExplain,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: granted ? c.primarySoft : c.surfaceAlt,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                granted
                    ? Icons.sensor_door_outlined
                    : Icons.lock_outline_rounded,
                color: granted ? c.primaryText : c.inkMuted,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    gate.name,
                    style: text.titleMedium?.copyWith(
                      color: granted ? null : c.inkMuted,
                    ),
                  ),
                  Text(
                    switch (decision) {
                      AccessGranted() =>
                        direction == OpenDirection.entry
                            ? l10n.gateEntry
                            : l10n.gateExit,
                      AccessDenied() => deniedText(l10n, decision),
                    },
                    style: text.bodySmall?.copyWith(
                      color: granted ? c.inkSoft : c.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (granted)
              FilledButton(onPressed: onOpen, child: Text(l10n.openGate)),
          ],
        ),
      ),
    );
  }
}

/// Frame 09.
class _NoneNearby extends StatelessWidget {
  const _NoneNearby();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(),
        Center(
          child: Container(
            width: 180,
            height: 180,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.surfaceAlt,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.bluetooth_disabled_rounded,
              size: 48,
              color: c.inkMuted,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          l10n.scanNoneTitle,
          style: text.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.scanNoneBody,
          style: text.bodyMedium?.copyWith(color: c.inkSoft),
          textAlign: TextAlign.center,
        ),
        const Spacer(),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
          onPressed: () => unawaited(context.read<ScanCubit>().start()),
          icon: const Icon(Icons.refresh_rounded),
          label: Text(l10n.scanSearchAgain),
        ),
        const SizedBox(height: 8),
        // Opening over the internet comes with stage 6.
        TextButton(onPressed: null, child: Text(l10n.openByInternet)),
      ],
    );
  }
}
