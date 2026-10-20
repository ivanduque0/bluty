import 'dart:async';

import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/bluetooth_gateway.dart';
import 'package:bluty/features/opening/presentation/bluetooth_readiness_cubit.dart';
import 'package:bluty/features/opening/presentation/waves.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// "Activa el Bluetooth" (frame 19), when it's off or not allowed. Pops
/// `true` once Bluetooth is ready (also when the person turned it on from the
/// settings and came back), so the opening goes on.
class BluetoothNeededPage extends StatelessWidget {
  const BluetoothNeededPage({required this.direction, super.key});

  /// "Entrar" or "Salir", as chosen.
  final OpenDirection direction;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final cubit = getIt<BluetoothReadinessCubit>();
      unawaited(cubit.check());
      return cubit;
    },
    child: BlocListener<BluetoothReadinessCubit, BluetoothReadinessState>(
      listenWhen: (previous, current) =>
          previous.radio != RadioState.ready &&
          current.radio == RadioState.ready,
      listener: (context, _) => context.pop(true),
      child: _BluetoothNeededView(direction: direction),
    ),
  );
}

class _BluetoothNeededView extends StatefulWidget {
  const _BluetoothNeededView({required this.direction});

  final OpenDirection direction;

  @override
  State<_BluetoothNeededView> createState() => _BluetoothNeededViewState();
}

class _BluetoothNeededViewState extends State<_BluetoothNeededView> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Back from the settings: check again.
    _lifecycle = AppLifecycleListener(
      onResume: () =>
          unawaited(context.read<BluetoothReadinessCubit>().check()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<BluetoothReadinessCubit, BluetoothReadinessState>(
          builder: (context, state) {
            final unsupported = state.radio == RadioState.unsupported;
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.direction == OpenDirection.entry
                                ? l10n.openEnter
                                : l10n.openLeave,
                            style: text.titleLarge,
                          ),
                          Text(l10n.byBluetooth, style: text.bodySmall),
                        ],
                      ),
                    ],
                  ),
                  const Spacer(),
                  const Center(child: _CallingRings()),
                  // The ring grows past the symbol: room for it, so it never
                  // reaches the title (and the symbol sits higher).
                  const SizedBox(
                    height:
                        24 + (_CallingRings.reach - _CallingRings.outer) / 2,
                  ),
                  Text(
                    l10n.bluetoothNeededTitle,
                    style: text.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    unsupported
                        ? l10n.bluetoothUnsupported
                        : l10n.bluetoothNeededBody,
                    style: text.bodyMedium?.copyWith(color: c.inkSoft),
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                    ),
                    onPressed: unsupported || state.busy
                        ? null
                        : () => unawaited(
                            context.read<BluetoothReadinessCubit>().fix(),
                          ),
                    child: state.busy
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.bluetoothNeededAction),
                  ),
                  const SizedBox(height: 8),
                  // Opening over the internet comes with stage 6.
                  TextButton(onPressed: null, child: Text(l10n.openByInternet)),
                  const SizedBox(height: 8),
                  Text(
                    l10n.bluetoothNeededHint,
                    style: text.bodySmall?.copyWith(color: c.inkMuted),
                    textAlign: TextAlign.center,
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

/// The Bluetooth icon with one ring slowly growing out of it and fading: a
/// soft call to turn it on, not a search (that's three quick waves). When the
/// phone asks for less motion, the design's two still rings instead. The
/// icon's circle stays either way.
class _CallingRings extends StatefulWidget {
  const _CallingRings();

  static const outer = 180.0;
  static const inner = 110.0;

  /// How far the ring grows: past where the design's outer ring ends.
  static const reach = 240.0;

  @override
  State<_CallingRings> createState() => _CallingRingsState();
}

class _CallingRingsState extends State<_CallingRings>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _wave.stop();
    } else if (!_wave.isAnimating) {
      _wave.repeat();
    }
  }

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = BlutyColors.of(context);
    // Opaque (the design's tone on the outer ring), so the wave starts hidden
    // behind it.
    final circle = Container(
      key: const ValueKey('bluetooth-ring-inner'),
      width: _CallingRings.inner,
      height: _CallingRings.inner,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          c.primary.withValues(alpha: 0.12),
          c.primarySoft,
        ),
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.bluetooth_rounded, size: 48, color: c.primaryText),
    );

    if (MediaQuery.disableAnimationsOf(context)) {
      return Container(
        key: const ValueKey('bluetooth-ring-outer'),
        width: _CallingRings.outer,
        height: _CallingRings.outer,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: c.primarySoft, shape: BoxShape.circle),
        child: circle,
      );
    }

    return SizedBox.square(
      dimension: _CallingRings.outer,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Wider than its place: the ring grows past it without taking more
          // room on the screen.
          OverflowBox(
            maxWidth: _CallingRings.reach,
            maxHeight: _CallingRings.reach,
            child: AnimatedBuilder(
              animation: _wave,
              builder: (context, _) => CustomPaint(
                size: const Size.square(_CallingRings.reach),
                painter: WavesPainter(
                  progress: _wave.value,
                  color: c.primary,
                  from: _CallingRings.inner / 2,
                  count: 1,
                ),
              ),
            ),
          ),
          circle,
        ],
      ),
    );
  }
}
