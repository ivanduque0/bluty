import 'dart:async';

import 'package:bluty/app/router.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:bluty/features/opening/domain/access_decision.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/open_channel.dart';
import 'package:bluty/features/opening/presentation/denial_text.dart';
import 'package:bluty/features/remote_opening/presentation/remote_gates_cubit.dart';
import 'package:bluty/features/remote_opening/presentation/remote_opening_cubit.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Every gate of the active contract, to open over the internet for
/// "Entrar" or "Salir". The ones the synced data says are blocked are grey,
/// with why, but they can be tried: the backend decides.
class RemoteGatesPage extends StatelessWidget {
  const RemoteGatesPage({required this.direction, super.key});

  final OpenDirection direction;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final cubit = getIt<RemoteGatesCubit>();
      unawaited(cubit.load());
      return cubit;
    },
    child: _RemoteGatesView(direction: direction),
  );
}

class _RemoteGatesView extends StatefulWidget {
  const _RemoteGatesView({required this.direction});

  final OpenDirection direction;

  @override
  State<_RemoteGatesView> createState() => _RemoteGatesViewState();
}

class _RemoteGatesViewState extends State<_RemoteGatesView> {
  /// One opening at a time: a second tap meanwhile does nothing.
  bool _opening = false;

  /// Back here, the gates are checked again: a window may have started, a
  /// sync may have run.
  Future<void> _open(RemoteOpeningRequest request) async {
    if (_opening) return;
    _opening = true;
    try {
      await RemoteOpeningRoute($extra: request).push<void>(context);
    } finally {
      _opening = false;
    }
    if (mounted) await context.read<RemoteGatesCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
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
                    onPressed: () => context.pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.direction == OpenDirection.entry
                              ? l10n.openEnter
                              : l10n.openLeave,
                          style: text.titleLarge,
                        ),
                        Text(l10n.byInternet, style: text.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
              Expanded(
                child: BlocBuilder<RemoteGatesCubit, RemoteGatesState>(
                  builder: (context, state) => switch (state) {
                    RemoteGatesLoading() => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    RemoteGatesEmpty() => Center(
                      child: Text(
                        l10n.remoteGatesNone,
                        style: text.bodyMedium?.copyWith(color: c.inkSoft),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    RemoteGatesLoaded(
                      :final membershipId,
                      :final contractName,
                      :final gates,
                    ) =>
                      ListView(
                        padding: const EdgeInsets.only(top: 18),
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: c.surface,
                              border: Border.all(color: c.line),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final (i, gate) in gates.indexed) ...[
                                  if (i > 0) Divider(height: 1, color: c.line),
                                  _GateRow(
                                    gate: gate,
                                    direction: widget.direction,
                                    onOpen: () => unawaited(
                                      _open(
                                        RemoteOpeningRequest(
                                          gateId: gate.gateId,
                                          gateName: gate.name,
                                          membershipId: membershipId,
                                          contractName: contractName,
                                          direction: widget.direction,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (gates.any((g) => g.decision is AccessDenied)) ...[
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  size: 16,
                                  color: c.inkMuted,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    l10n.remoteGatesGreyHint,
                                    style: text.bodySmall?.copyWith(
                                      color: c.inkMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Abrir" for every gate; a grey one says why it looks blocked.
class _GateRow extends StatelessWidget {
  const _GateRow({
    required this.gate,
    required this.direction,
    required this.onOpen,
  });

  final RemoteGate gate;
  final OpenDirection direction;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    final decision = gate.decision;
    final granted = decision is AccessGranted;

    return InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: granted ? c.internetSoft : c.surfaceAlt,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                granted
                    ? Icons.sensor_door_outlined
                    : Icons.lock_outline_rounded,
                color: granted ? c.internet : c.inkMuted,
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
                      AccessDenied() => deniedText(
                        l10n,
                        decision,
                        channel: OpenChannel.internet,
                      ),
                    },
                    style: text.bodySmall?.copyWith(
                      color: granted ? c.inkSoft : c.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (granted)
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: c.internet,
                  foregroundColor: c.onHero,
                ),
                onPressed: onOpen,
                child: Text(l10n.openGate),
              )
            else
              OutlinedButton(onPressed: onOpen, child: Text(l10n.openGate)),
          ],
        ),
      ),
    );
  }
}
