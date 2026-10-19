import 'dart:async';

import 'package:bluty/core/database/app_database.dart';
import 'package:bluty/features/home/data/local_profile_repository.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

MembershipsCompanion _membership(
  String id, {
  required int position,
  String role = 'primary',
  bool suspended = false,
}) => MembershipsCompanion.insert(
  id: id,
  role: role,
  suspended: suspended,
  scheduleMode: 'always',
  unitId: 'un-$id',
  unitLabel: 'Apto $id',
  contractId: 'c-$id',
  contractName: 'Building $id',
  contractTimezone: 'America/Caracas',
  position: position,
  maxPrimaryPerUnit: const Value(2),
  maxSecondaryPerUnit: const Value(4),
  maxEmployeePerUnit: const Value(3),
);

void main() {
  late AppDatabase db;
  late LocalProfileRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = LocalProfileRepository(db);
  });
  tearDown(() => db.close());

  Future<void> synced() async {
    await db
        .into(db.users)
        .insert(
          UsersCompanion.insert(
            id: 'u1',
            fullName: 'María Pérez',
            phone: '+584121234567',
            deviceName: const Value('Pixel 8'),
            deviceBoundAt: Value(DateTime.utc(2026, 10)),
          ),
        );
    // Inserted out of order: the API's order is `position`.
    await db.into(db.memberships).insert(_membership('m2', position: 1));
    await db
        .into(db.memberships)
        .insert(_membership('m1', position: 0, role: 'employee'));
    await db.saveSyncState(
      syncedAt: DateTime.utc(2026, 10, 18, 12),
      validityDays: 7,
    );
  }

  test('has no profile before the first sync', () async {
    expect(await repository.watchProfile().first, isNull);
  });

  test('reads who is logged in and their units, in the API order', () async {
    await synced();

    final profile = (await repository.watchProfile().first)!;

    expect(
      profile.user,
      const ProfileUser(
        id: 'u1',
        fullName: 'María Pérez',
        phone: '+584121234567',
      ),
    );
    expect(profile.device?.name, 'Pixel 8');
    expect(profile.device?.boundAt.toUtc(), DateTime.utc(2026, 10));
    expect([for (final m in profile.memberships) m.id], ['m1', 'm2']);
    final first = profile.memberships.first;
    expect(
      (first.role, first.unitLabel, first.contractName, first.suspended),
      (MemberRole.employee, 'Apto m1', 'Building m1', false),
    );
    expect(
      first.limits,
      const MemberLimits(primary: 2, secondary: 4, employee: 3),
    );
    expect(profile.validity.syncedAt.toUtc(), DateTime.utc(2026, 10, 18, 12));
    expect(profile.validity.validityDays, 7);
    expect(profile.activeMembershipId, isNull);
  });

  test(
    'without known limits (not synced since schema 5) there are none',
    () async {
      await synced();
      await db
          .update(db.memberships)
          .write(
            const MembershipsCompanion(
              maxPrimaryPerUnit: Value(null),
              maxSecondaryPerUnit: Value(null),
              maxEmployeePerUnit: Value(null),
            ),
          );

      final profile = (await repository.watchProfile().first)!;

      expect(profile.memberships.first.limits, isNull);
    },
  );

  test('without a known bound phone there is no device', () async {
    await synced();
    await db
        .update(db.users)
        .write(
          const UsersCompanion(
            deviceName: Value(null),
            deviceBoundAt: Value(null),
          ),
        );

    expect((await repository.watchProfile().first)!.device, isNull);
  });

  test('a role this version of the app does not know is unknown', () async {
    await synced();
    await (db.update(db.memberships)..where((m) => m.id.equals('m1'))).write(
      const MembershipsCompanion(role: Value('unknown')),
    );

    final profile = (await repository.watchProfile().first)!;

    expect(profile.memberships.first.role, MemberRole.unknown);
  });

  test('the chosen contract is kept on the phone and the profile follows '
      'it', () async {
    await synced();
    final profiles = StreamIterator<Profile?>(repository.watchProfile());
    await profiles.moveNext();
    expect(profiles.current?.activeMembership?.id, 'm1');

    await repository.setActiveMembership('m2');
    await profiles.moveNext();

    expect(profiles.current?.activeMembershipId, 'm2');
    expect(profiles.current?.activeMembership?.id, 'm2');
    expect(await db.preference('active_membership_id'), 'm2');
    await profiles.cancel();
  });

  test('a sync landing updates the profile', () async {
    final profiles = StreamIterator<Profile?>(repository.watchProfile());
    await profiles.moveNext();
    expect(profiles.current, isNull);

    await synced();
    while ((profiles.current?.memberships.length ?? 0) < 2) {
      await profiles.moveNext();
    }

    expect(profiles.current?.user.firstName, 'María');
    await profiles.cancel();
  });
}
