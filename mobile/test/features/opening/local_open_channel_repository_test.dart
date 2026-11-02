import 'package:bluty/core/database/app_database.dart';
import 'package:bluty/features/opening/data/local_open_channel_repository.dart';
import 'package:bluty/features/opening/domain/open_channel.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late LocalOpenChannelRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = LocalOpenChannelRepository(db);
  });
  tearDown(() => db.close());

  test('Bluetooth until something else is chosen', () async {
    expect(await repository.watchChannel().first, OpenChannel.bluetooth);
  });

  test('the choice is kept on the phone, and followed', () async {
    final seen = repository.watchChannel().take(2).toList();
    await Future<void>.delayed(Duration.zero);

    await repository.setChannel(OpenChannel.internet);

    expect(await seen, [OpenChannel.bluetooth, OpenChannel.internet]);
    expect(await db.preference('open_channel'), 'internet');
  });

  test("a value this version doesn't know: Bluetooth", () async {
    await db.setPreference('open_channel', 'carrier_pigeon');

    expect(await repository.watchChannel().first, OpenChannel.bluetooth);
  });

  test('signing out forgets it, like the other choices', () async {
    await repository.setChannel(OpenChannel.internet);

    await db.clear();

    expect(await repository.watchChannel().first, OpenChannel.bluetooth);
  });
}
