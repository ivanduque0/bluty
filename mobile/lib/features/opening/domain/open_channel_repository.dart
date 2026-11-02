import 'package:bluty/features/opening/domain/open_channel.dart';

/// How the person chose to open on "Abrir", kept on the phone.
abstract interface class OpenChannelRepository {
  /// Bluetooth until something else is chosen. Emits again whenever it
  /// changes.
  Stream<OpenChannel> watchChannel();

  Future<void> setChannel(OpenChannel channel);
}
