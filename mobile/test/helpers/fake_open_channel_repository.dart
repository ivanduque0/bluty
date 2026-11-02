import 'dart:async';

import 'package:bluty/features/opening/domain/open_channel.dart';
import 'package:bluty/features/opening/domain/open_channel_repository.dart';

/// The choice kept in memory, as the phone's `Preferences` would.
class FakeOpenChannelRepository implements OpenChannelRepository {
  FakeOpenChannelRepository([this.channel = OpenChannel.bluetooth]);

  OpenChannel channel;
  final _changes = StreamController<OpenChannel>.broadcast();

  @override
  Stream<OpenChannel> watchChannel() async* {
    yield channel;
    yield* _changes.stream;
  }

  @override
  Future<void> setChannel(OpenChannel channel) async {
    this.channel = channel;
    _changes.add(channel);
  }
}
