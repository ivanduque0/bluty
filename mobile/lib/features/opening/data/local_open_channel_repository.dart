import 'package:bluty/core/database/app_database.dart';
import 'package:bluty/features/opening/domain/open_channel.dart';
import 'package:bluty/features/opening/domain/open_channel_repository.dart';
import 'package:injectable/injectable.dart';

/// [OpenChannelRepository] in the local database's `Preferences`, which
/// signing out wipes.
@LazySingleton(as: OpenChannelRepository)
class LocalOpenChannelRepository implements OpenChannelRepository {
  LocalOpenChannelRepository(this._db);

  final AppDatabase _db;

  static const _key = 'open_channel';

  @override
  Stream<OpenChannel> watchChannel() =>
      (_db.select(_db.preferences)..where((row) => row.key.equals(_key)))
          .watchSingleOrNull()
          .map(
            (row) => OpenChannel.values.firstWhere(
              (channel) => channel.name == row?.value,
              orElse: () => OpenChannel.bluetooth,
            ),
          )
          .distinct();

  @override
  Future<void> setChannel(OpenChannel channel) =>
      _db.setPreference(_key, channel.name);
}
