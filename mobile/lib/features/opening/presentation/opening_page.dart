import 'dart:async';

import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:bluty/features/opening/domain/access_decision.dart';
import 'package:bluty/features/opening/domain/access_policy.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/open_gate.dart';
import 'package:bluty/features/opening/domain/opening_membership.dart';
import 'package:bluty/features/opening/presentation/denial_text.dart';
import 'package:bluty/features/opening/presentation/opening_cubit.dart';
import 'package:bluty/features/opening/presentation/opening_result_views.dart';
import 'package:bluty/features/opening/presentation/schedule_summary.dart';
import 'package:bluty/features/opening/presentation/waves.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

/// Opening a gate over Bluetooth (frame 11) and how it ended: opened (12),
/// denied (13, 21, 22) or failed (24).
class OpeningPage extends StatelessWidget {
  const OpeningPage({required this.request, super.key});

  final OpeningRequest request;

  @override
  Widget build(BuildContext context) {
    // Read here: the provider's create can't depend on the localizations.
    final reason = AppLocalizations.of(context).openingBiometricReason;
    return BlocProvider(
      create: (_) {
        final cubit = getIt<OpeningCubit>();
        unawaited(cubit.start(request, biometricReason: reason));
        return cubit;
      },
      child: BlocConsumer<OpeningCubit, OpeningState>(
        // The fingerprint / Face ID not confirmed: back to the list.
        listenWhen: (_, state) => state is OpeningCancelled,
        listener: (context, _) => context.pop(),
        builder: (context, state) => switch (state) {
          OpeningChecking() => _Connecting(request: request, step: null),
          OpeningInProgress(:final step) => _Connecting(
            request: request,
            step: step,
          ),
          OpeningOpened(:final at) => _Opened(request: request, at: at),
          OpeningUnsuccessful(:final failure) => _Failed(
            request: request,
            failure: failure,
          ),
          OpeningDenied(:final decision, :final membership) => _Denied(
            request: request,
            decision: decision,
            membership: membership,
          ),
          OpeningCancelled() => const Scaffold(),
        },
      ),
    );
  }
}

String _direction(AppLocalizations l10n, OpenDirection direction) =>
    direction == OpenDirection.entry ? l10n.gateEntry : l10n.gateExit;

/// Frame 11. [step] null while it checks the access and the fingerprint.
class _Connecting extends StatelessWidget {
  const _Connecting({required this.request, required this.step});

  final OpeningRequest request;
  final OpeningStep? step;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    final verifying = step == OpeningStep.verifying;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OpeningHeader(
                title: request.gateName,
                subtitle:
                    '${_direction(l10n, request.direction)} · '
                    '${request.controllerName ?? request.contractName}',
              ),
              // The beacon shrinks to fit short screens.
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Flexible(child: FittedBox(child: _Beacon())),
                    const SizedBox(height: 28),
                    Text(
                      l10n.openingConnecting,
                      style: text.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.openingKeepClose,
                      style: text.bodyMedium?.copyWith(color: c.inkSoft),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: c.surface,
                  border: Border.all(color: c.line),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Step(label: l10n.openingStepFound, state: _StepState.done),
                    const SizedBox(height: 12),
                    _Step(
                      label: l10n.openingStepConnecting,
                      state: verifying ? _StepState.done : _StepState.current,
                    ),
                    const SizedBox(height: 12),
                    _Step(
                      label: l10n.openingStepVerifying,
                      state: verifying
                          ? _StepState.current
                          : _StepState.pending,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.wifi_off_rounded, size: 16, color: c.inkMuted),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      l10n.openingWorksOffline,
                      style: text.bodySmall?.copyWith(color: c.inkMuted),
                    ),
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

/// The Bluetooth button in green waves while it talks to the controller;
/// the design's still rings when the phone asks for less motion.
class _Beacon extends StatefulWidget {
  const _Beacon();

  static const size = 300.0;
  static const button = 172.0;

  @override
  State<_Beacon> createState() => _BeaconState();
}

class _BeaconState extends State<_Beacon> with SingleTickerProviderStateMixin {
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
    return SizedBox.square(
      dimension: _Beacon.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (MediaQuery.disableAnimationsOf(context)) ...[
            _circle(_Beacon.size, c.primarySoft),
            _circle(
              236,
              Color.alphaBlend(
                c.primary.withValues(alpha: 0.12),
                c.primarySoft,
              ),
            ),
          ] else
            AnimatedBuilder(
              animation: _waves,
              builder: (context, _) => CustomPaint(
                size: const Size.square(_Beacon.size),
                painter: WavesPainter(
                  progress: _waves.value,
                  color: c.primary,
                  from: _Beacon.button / 2,
                  count: 3,
                ),
              ),
            ),
          Container(
            width: _Beacon.button,
            height: _Beacon.button,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [c.heroTop, c.heroBottom],
              ),
              boxShadow: [
                BoxShadow(
                  color: c.primaryText.withValues(alpha: 0.33),
                  offset: const Offset(0, 14),
                  blurRadius: 30,
                ),
              ],
            ),
            child: Icon(Icons.bluetooth_rounded, size: 72, color: c.onHero),
          ),
        ],
      ),
    );
  }
}

Widget _circle(double size, Color color) => Container(
  width: size,
  height: size,
  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
);

enum _StepState { done, current, pending }

class _Step extends StatelessWidget {
  const _Step({required this.label, required this.state});

  final String label;
  final _StepState state;

  @override
  Widget build(BuildContext context) {
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: state == _StepState.done ? c.primary : null,
            border: switch (state) {
              _StepState.done => null,
              _StepState.current => Border.all(color: c.primary, width: 2),
              _StepState.pending => Border.all(color: c.line, width: 2),
            },
          ),
          child: switch (state) {
            _StepState.done => Icon(
              Icons.check_rounded,
              size: 14,
              color: c.onPrimary,
            ),
            _StepState.current => _circle(8, c.primary),
            _StepState.pending => null,
          },
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: text.bodyMedium?.copyWith(
              color: state == _StepState.pending ? c.inkMuted : c.ink,
              fontWeight: state == _StepState.current ? FontWeight.w600 : null,
            ),
          ),
        ),
      ],
    );
  }
}

/// Frame 12.
class _Opened extends StatelessWidget {
  const _Opened({required this.request, required this.at});

  final OpeningRequest request;
  final DateTime at;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final time = DateFormat.Hm(l10n.localeName).format(at);
    return OpenedView(
      subtitle: l10n.openedToday(request.contractName, time),
      channelIcon: Icons.bluetooth_rounded,
      channelLabel: l10n.openedByBluetooth,
    );
  }
}

/// Frame 24.
class _Failed extends StatelessWidget {
  const _Failed({required this.request, required this.failure});

  final OpeningRequest request;
  final OpeningFailure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    return OpeningResultView(
      title: request.gateName,
      subtitle:
          '${_direction(l10n, request.direction)} · '
          '${request.controllerName ?? request.contractName}',
      tone: (soft: c.dangerSoft, strong: c.dangerText),
      icon: switch (failure) {
        // Bluetooth worked: it's the gate.
        OpeningFailure.actuatorUnreachable ||
        OpeningFailure.actuatorRejected => Icons.error_outline_rounded,
        _ => Icons.bluetooth_disabled_rounded,
      },
      heading: l10n.failedTitle,
      body: switch (failure) {
        OpeningFailure.notConnected => l10n.failedNotConnected,
        OpeningFailure.noAnswer => l10n.failedNoAnswer,
        OpeningFailure.rejected => l10n.failedRejected,
        OpeningFailure.actuatorUnreachable => l10n.remoteFailedUnreachable,
        OpeningFailure.actuatorRejected => l10n.remoteFailedRejected,
      },
      onRetry: () => unawaited(context.read<OpeningCubit>().retry()),
    );
  }
}

/// Frames 13, 21 and 22, and the rest in short.
class _Denied extends StatelessWidget {
  const _Denied({
    required this.request,
    required this.decision,
    required this.membership,
  });

  final OpeningRequest request;
  final AccessDenied decision;
  final OpeningMembership? membership;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final title = request.gateName;
    final subtitle =
        '${_direction(l10n, request.direction)} · ${request.contractName}';
    final grey = (soft: c.surfaceAlt, strong: c.inkSoft);
    final who = OpeningNote(text: l10n.deniedRestrictedWho);

    return switch (decision.reason) {
      DenialReason.membershipSuspended => OpeningResultView(
        title: title,
        subtitle: subtitle,
        tone: (soft: c.dangerSoft, strong: c.dangerText),
        icon: Icons.block_rounded,
        heading: l10n.deniedSuspendedTitle,
        body: l10n.deniedSuspendedBody(membership?.unitLabel ?? ''),
      ),
      DenialReason.gateRestricted => OpeningResultView(
        title: title,
        subtitle: subtitle,
        tone: grey,
        icon: Icons.lock_outline_rounded,
        heading: l10n.deniedRestrictedTitle,
        body: switch (decision.level) {
          RestrictionLevel.contract => l10n.deniedRestrictedBuildingBody,
          RestrictionLevel.unit => l10n.deniedRestrictedUnitBody,
          RestrictionLevel.membership => l10n.deniedRestrictedYouBody,
          RestrictionLevel.unknown || null => l10n.deniedRestrictedBuildingBody,
        },
        extra: who,
      ),
      DenialReason.serviceRestricted => OpeningResultView(
        title: title,
        subtitle: subtitle,
        tone: grey,
        icon: Icons.bluetooth_disabled_rounded,
        heading: l10n.deniedRestrictedTitle,
        body: l10n.deniedBluetoothBody,
        extra: who,
      ),
      DenialReason.outsideSchedule => OpeningResultView(
        title: title,
        subtitle: subtitle,
        tone: (soft: c.warningSoft, strong: c.warning),
        icon: Icons.schedule_rounded,
        heading: l10n.deniedScheduleTitle,
        body: _nextOpening(l10n, decision.nextOpening, membership),
        extra: membership == null
            ? null
            : _ScheduleCard(schedule: membership!.schedule),
      ),
      _ => OpeningResultView(
        title: title,
        subtitle: subtitle,
        tone: grey,
        icon: Icons.lock_outline_rounded,
        heading: l10n.deniedGenericTitle,
        body: deniedText(l10n, decision),
      ),
    };
  }
}

/// "Podrás abrir esta puerta de nuevo mañana a las 7:00.", in the contract's
/// days.
String _nextOpening(
  AppLocalizations l10n,
  NextOpening? next,
  OpeningMembership? membership,
) {
  if (next == null || membership == null) return l10n.deniedScheduleNone;
  final time = formatMinute(next.minute);
  switch (next.daysAhead) {
    case 0:
      return l10n.deniedScheduleToday(time);
    case 1:
      return l10n.deniedScheduleTomorrow(time);
  }
  // The zone as the rules found it; the phone's if unknown (it was, to have
  // a next opening).
  final location = contractLocation(membership.timeZone) ?? tz.local;
  final today = tz.TZDateTime.now(location);
  final day = DateTime(today.year, today.month, today.day + next.daysAhead);
  return l10n.deniedScheduleOn(
    DateFormat.EEEE(l10n.localeName).format(day),
    time,
  );
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({required this.schedule});

  final List<ScheduleRule> schedule;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.yourSchedule,
            style: text.labelMedium?.copyWith(
              color: c.inkMuted,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.6,
            ),
          ),
          for (final (days, hours) in summarizeSchedule(
            schedule,
            l10n.localeName,
          )) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(days, style: text.bodyMedium)),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    hours,
                    textAlign: TextAlign.end,
                    style: text.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
