import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/sync/domain/sync_validity.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

ProfileUser _user(String fullName) =>
    ProfileUser(id: 'u1', fullName: fullName, phone: '+584121234567');

void main() {
  test('the first name and initials come from the full name', () {
    final user = _user('  María   Pérez Gómez ');

    expect(user.firstName, 'María');
    expect(user.initials, 'MP');
  });

  test('a single name gives one initial', () {
    expect(_user('maría').initials, 'M');
  });

  test('a Venezuelan phone is shown grouped', () {
    expect(_user('María').displayPhone, '+58 412 123 4567');
  });

  test('any other phone is shown as stored', () {
    const user = ProfileUser(id: 'u1', fullName: 'Ann', phone: '+353871234567');

    expect(user.displayPhone, '+353871234567');
  });

  group('the active contract', () {
    final second = profile.memberships.single.copyWith(
      id: 'm2',
      contractId: 'c2',
      contractName: 'Oficinas Chacao',
    );
    final two = profile.copyWith(
      memberships: [profile.memberships.single, second],
    );

    test('is the one chosen on this phone', () {
      expect(two.copyWith(activeMembershipId: 'm2').activeMembership, second);
    });

    test(
      'is the first one when none was chosen, or the chosen one is gone',
      () {
        expect(two.activeMembership?.id, 'm1');
        expect(
          two.copyWith(activeMembershipId: 'gone').activeMembership?.id,
          'm1',
        );
      },
    );

    test('there is none without memberships', () {
      expect(profile.copyWith(memberships: []).activeMembership, isNull);
    });
  });

  group('days left offline', () {
    final validity = SyncValidity(
      syncedAt: DateTime.utc(2026, 10, 18, 12),
      validityDays: 7,
    );

    test('counts whole days: just synced, 6 more', () {
      expect(validity.daysLeftAt(DateTime.utc(2026, 10, 18, 13)), 6);
    });

    test('is 0 on the last day and once expired', () {
      expect(validity.daysLeftAt(DateTime.utc(2026, 10, 25, 1)), 0);
      expect(validity.daysLeftAt(DateTime.utc(2026, 11, 2)), 0);
    });
  });
}
