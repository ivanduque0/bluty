import 'dart:async';

import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/bluetooth_gateway.dart';
import 'package:bluty/features/opening/presentation/bluetooth_readiness_cubit.dart';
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
                  Center(
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: c.primarySoft,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.bluetooth_rounded,
                        size: 44,
                        color: c.primaryText,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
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
