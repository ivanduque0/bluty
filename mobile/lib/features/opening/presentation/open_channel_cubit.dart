import 'dart:async';

import 'package:bluty/features/opening/domain/open_channel.dart';
import 'package:bluty/features/opening/domain/open_channel_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// "Bluetooth" or "Internet" on "Abrir", as chosen on this phone.
@injectable
class OpenChannelCubit extends Cubit<OpenChannel> {
  OpenChannelCubit(this._channels) : super(OpenChannel.bluetooth);

  final OpenChannelRepository _channels;
  StreamSubscription<OpenChannel>? _subscription;

  void watch() {
    unawaited(_subscription?.cancel());
    _subscription = _channels.watchChannel().listen(
      emit,
      // Unreadable: Bluetooth, which works without internet.
      onError: (Object _) {},
    );
  }

  /// Kept on the phone; the state follows what's stored.
  Future<void> choose(OpenChannel channel) => _channels.setChannel(channel);

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
