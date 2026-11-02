import 'dart:async';

import 'package:bluty/app/router.dart';
import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/open_channel.dart';
import 'package:bluty/features/opening/domain/open_channel_repository.dart';
import 'package:bluty/features/opening/presentation/opening_result_views.dart';
import 'package:bluty/features/opening/presentation/waves.dart';
import 'package:bluty/features/remote_opening/domain/remote_opening.dart';
import 'package:bluty/features/remote_opening/presentation/remote_opening_cubit.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Opening a gate over the internet, and how it ended, in the Bluetooth
/// screens' style with the internet's colour.
class RemoteOpeningPage extends StatelessWidget {
  const RemoteOpeningPage({required this.request, super.key});

  final RemoteOpeningRequest request;

  @override
  Widget build(BuildContext context) {
    // Read here: the provider's create can't depend on the localizations.
    final reason = AppLocalizations.of(context).openingBiometricReason;
    return BlocProvider(
      create: (_) {
        final cubit = getIt<RemoteOpeningCubit>();
        unawaited(cubit.start(request, biometricReason: reason));
        return cubit;
      },
      child: BlocConsumer<RemoteOpeningCubit, RemoteOpeningState>(
        // The fingerprint / Face ID not confirmed: back to the list.
        listenWhen: (_, state) => state is RemoteOpeningCancelled,
        listener: (context, _) => context.pop(),
        builder: (context, state) => switch (state) {
          RemoteOpeningChecking() ||
          RemoteOpeningInProgress() => _Waiting(request: request),
          RemoteOpeningOpened(:final at) => _Opened(request: request, at: at),
          RemoteOpeningDenied(:final reason) => _Denied(
            request: request,
            reason: reason,
          ),
          RemoteOpeningUnsuccessful(:final reason) => _Failed(
            request: request,
            reason: reason,
          ),
          RemoteOpeningOffline() => _Offline(request: request),
          RemoteOpeningError(:final failure) => _Error(
            request: request,
            failure: failure,
          ),
          RemoteOpeningCancelled() => const Scaffold(),
        },
      ),
    );
  }
}

String _subtitle(AppLocalizations l10n, RemoteOpeningRequest request) {
  final direction = request.direction == OpenDirection.entry
      ? l10n.gateEntry
      : l10n.gateExit;
  return '$direction · ${l10n.byInternet}';
}

OpeningTone _danger(BlutyColors c) =>
    (soft: c.dangerSoft, strong: c.dangerText);

/// Back to "Abrir" set to Bluetooth, for a gate the internet can't reach.
Future<void> _useBluetooth(BuildContext context) async {
  await getIt<OpenChannelRepository>().setChannel(OpenChannel.bluetooth);
  if (context.mounted) const OpenRoute().go(context);
}

class _BluetoothButton extends StatelessWidget {
  const _BluetoothButton();

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
    onPressed: () => unawaited(_useBluetooth(context)),
    icon: const Icon(Icons.bluetooth_rounded),
    label: Text(AppLocalizations.of(context).openOverBluetooth),
  );
}

/// "Abriendo…": the internet's waves while the backend and the controller
/// answer (up to 15 s).
class _Waiting extends StatefulWidget {
  const _Waiting({required this.request});

  final RemoteOpeningRequest request;

  @override
  State<_Waiting> createState() => _WaitingState();
}

class _WaitingState extends State<_Waiting>
    with SingleTickerProviderStateMixin {
  static const _size = 300.0;
  static const _button = 172.0;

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
              OpeningHeader(
                title: widget.request.gateName,
                subtitle: _subtitle(l10n, widget.request),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: FittedBox(
                        child: SizedBox.square(
                          dimension: _size,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              if (MediaQuery.disableAnimationsOf(context))
                                Container(
                                  width: _size,
                                  height: _size,
                                  decoration: BoxDecoration(
                                    color: c.internetSoft,
                                    shape: BoxShape.circle,
                                  ),
                                )
                              else
                                AnimatedBuilder(
                                  animation: _waves,
                                  builder: (context, _) => CustomPaint(
                                    size: const Size.square(_size),
                                    painter: WavesPainter(
                                      progress: _waves.value,
                                      color: c.internet,
                                      from: _button / 2,
                                      count: 3,
                                    ),
                                  ),
                                ),
                              Container(
                                width: _button,
                                height: _button,
                                decoration: BoxDecoration(
                                  color: c.internet,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.wifi_rounded,
                                  size: 72,
                                  color: c.onHero,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      l10n.remoteOpeningWaiting,
                      style: text.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.remoteOpeningWaitingBody,
                      style: text.bodyMedium?.copyWith(color: c.inkSoft),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Opened extends StatelessWidget {
  const _Opened({required this.request, required this.at});

  final RemoteOpeningRequest request;
  final DateTime at;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final time = DateFormat.Hm(l10n.localeName).format(at);
    return OpenedView(
      subtitle: l10n.openedToday(request.contractName, time),
      channelIcon: Icons.wifi_rounded,
      channelLabel: l10n.openedByInternet,
    );
  }
}

class _Denied extends StatelessWidget {
  const _Denied({required this.request, required this.reason});

  final RemoteOpeningRequest request;
  final RemoteDenialReason reason;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final grey = (soft: c.surfaceAlt, strong: c.inkSoft);
    final (heading, body, tone, icon) = switch (reason) {
      RemoteDenialReason.membershipSuspended => (
        l10n.deniedSuspendedTitle,
        l10n.remoteDeniedSuspended,
        _danger(c),
        Icons.block_rounded,
      ),
      RemoteDenialReason.gateRestricted => (
        l10n.deniedRestrictedTitle,
        l10n.remoteDeniedGateRestricted,
        grey,
        Icons.lock_outline_rounded,
      ),
      RemoteDenialReason.serviceRestricted => (
        l10n.deniedRestrictedTitle,
        l10n.remoteDeniedInternetBody,
        grey,
        Icons.wifi_off_rounded,
      ),
      RemoteDenialReason.outsideSchedule => (
        l10n.deniedScheduleTitle,
        l10n.remoteDeniedOutsideSchedule,
        (soft: c.warningSoft, strong: c.warning),
        Icons.schedule_rounded,
      ),
      _ => (
        l10n.deniedGenericTitle,
        switch (reason) {
          RemoteDenialReason.gateNotInContract =>
            l10n.remoteDeniedNotInContract,
          RemoteDenialReason.membershipDeleted => l10n.remoteDeniedDeleted,
          RemoteDenialReason.membershipNotYetValid =>
            l10n.remoteDeniedNotYetValid,
          RemoteDenialReason.membershipExpired => l10n.remoteDeniedExpired,
          RemoteDenialReason.invalidChannel => l10n.remoteDeniedChannel,
          RemoteDenialReason.invalidRole ||
          RemoteDenialReason.invalidScheduleMode => l10n.deniedUpdateApp,
          _ => l10n.remoteDeniedOther,
        },
        grey,
        Icons.lock_outline_rounded,
      ),
    };
    final restricted =
        reason == RemoteDenialReason.gateRestricted ||
        reason == RemoteDenialReason.serviceRestricted;
    return OpeningResultView(
      title: request.gateName,
      subtitle: _subtitle(l10n, request),
      tone: tone,
      icon: icon,
      heading: heading,
      body: body,
      extra: restricted ? OpeningNote(text: l10n.deniedRestrictedWho) : null,
    );
  }
}

/// Allowed, but it didn't open: "Intentar de nuevo" is a new attempt.
class _Failed extends StatelessWidget {
  const _Failed({required this.request, required this.reason});

  final RemoteOpeningRequest request;
  final RemoteFailureReason reason;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final offline = reason == RemoteFailureReason.controllerOffline;
    return OpeningResultView(
      title: request.gateName,
      subtitle: _subtitle(l10n, request),
      tone: offline ? (soft: c.internetSoft, strong: c.internet) : _danger(c),
      icon: Icons.wifi_off_rounded,
      heading: offline ? l10n.remoteOfflineControllerTitle : l10n.failedTitle,
      body: switch (reason) {
        RemoteFailureReason.controllerOffline =>
          l10n.remoteOfflineControllerBody,
        RemoteFailureReason.controllerTimeout => l10n.remoteFailedTimeout,
        RemoteFailureReason.actuatorUnreachable => l10n.remoteFailedUnreachable,
        RemoteFailureReason.actuatorRejected => l10n.remoteFailedRejected,
        RemoteFailureReason.unknown => l10n.remoteFailedUnknown,
      },
      extra: offline ? const _BluetoothButton() : null,
      retryLabel: l10n.tryAgain,
      onRetry: () => unawaited(context.read<RemoteOpeningCubit>().openAgain()),
    );
  }
}

/// No connection: "Reintentar" the same attempt, or Bluetooth.
class _Offline extends StatelessWidget {
  const _Offline({required this.request});

  final RemoteOpeningRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    return OpeningResultView(
      title: request.gateName,
      subtitle: _subtitle(l10n, request),
      tone: (soft: c.internetSoft, strong: c.internet),
      icon: Icons.wifi_off_rounded,
      heading: l10n.remoteOfflineTitle,
      body: l10n.remoteOfflineBody,
      extra: const _BluetoothButton(),
      onRetry: () => unawaited(context.read<RemoteOpeningCubit>().retry()),
    );
  }
}

/// The server refused the request itself.
class _Error extends StatelessWidget {
  const _Error({required this.request, required this.failure});

  final RemoteOpeningRequest request;
  final RemoteOpeningFailure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final cubit = context.read<RemoteOpeningCubit>();
    return OpeningResultView(
      title: request.gateName,
      subtitle: _subtitle(l10n, request),
      tone: _danger(c),
      icon: Icons.error_outline_rounded,
      heading: l10n.remoteErrorTitle,
      body: switch (failure) {
        RemoteOpeningFailure.membershipNotFound => l10n.remoteErrorMembership,
        RemoteOpeningFailure.gateNotFound => l10n.remoteErrorGate,
        RemoteOpeningFailure.deviceMismatch => l10n.remoteErrorDevice,
        RemoteOpeningFailure.eventIdTaken => l10n.remoteErrorEventId,
        RemoteOpeningFailure.tooManyAttempts => l10n.remoteErrorTooMany,
        RemoteOpeningFailure.offline ||
        RemoteOpeningFailure.unexpected => l10n.remoteErrorUnexpected,
      },
      // The same attempt where it may still get an outcome; a new one when
      // its id was the problem; nothing to retry otherwise.
      retryLabel: failure == RemoteOpeningFailure.eventIdTaken
          ? l10n.tryAgain
          : null,
      onRetry: switch (failure) {
        RemoteOpeningFailure.tooManyAttempts ||
        RemoteOpeningFailure.offline ||
        RemoteOpeningFailure.unexpected => () => unawaited(cubit.retry()),
        RemoteOpeningFailure.eventIdTaken => () => unawaited(cubit.openAgain()),
        RemoteOpeningFailure.membershipNotFound ||
        RemoteOpeningFailure.gateNotFound ||
        RemoteOpeningFailure.deviceMismatch => null,
      },
    );
  }
}
