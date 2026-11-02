import 'dart:async';

import 'package:bluty/core/di/injection.dart';
import 'package:bluty/features/opening/domain/open_channel.dart';
import 'package:bluty/features/opening/domain/open_channel_repository.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// "Abrir por internet" where Bluetooth can't help: back to "Abrir", now set
/// to the internet (and kept so).
class SwitchToInternetButton extends StatelessWidget {
  const SwitchToInternetButton({super.key});

  Future<void> _switch(BuildContext context) async {
    await getIt<OpenChannelRepository>().setChannel(OpenChannel.internet);
    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => unawaited(_switch(context)),
    child: Text(AppLocalizations.of(context).openByInternet),
  );
}
