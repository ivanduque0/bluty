import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/core/time/time_zones.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/domain/profile_repository.dart';
import 'package:bluty/features/opening/domain/access_decision.dart';
import 'package:bluty/features/opening/domain/opening_membership.dart';
import 'package:bluty/features/opening/domain/opening_repository.dart';
import 'package:bluty/features/remote_opening/presentation/remote_gates_cubit.dart';
import 'package:bluty/features/sync/domain/sync_validity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class _MockOpening extends Mock implements OpeningRepository;

class _MockProfiles extends Mock implements ProfileRepository;

OpeningMembership _membership(String id, {bool suspended = false}) =>
    OpeningMembership(
      id: id,
      contractId: 'torres',
      contractName: 'Torres del Parque',
      unitId: 'un-1',
      unitLabel: 'Apto 301',
      role: MemberRole.primary,
      suspended: suspended,
      scheduleMode: ScheduleMode.always,
      schedule: const [],
      timeZone: 'America/Bogota',
      gates: const {
        'g-pool': GateAccess(name: 'Piscina', allowed: true),
        'g-car': GateAccess(name: 'Portón vehicular', allowed: true),
        'g-gym': GateAccess(
          name: 'Gimnasio',
          allowed: false,
          restrictedAt: RestrictionLevel.contract,
        ),
      },
      services: const {
        OpeningService.bluetooth: ServiceAccess(allowed: true),
        OpeningService.internet: ServiceAccess(allowed: true),
      },
    );

void main() {
  late _MockOpening opening;
  late _MockProfiles profiles;

  setUpAll(loadTimeZones);

  setUp(() {
    opening = _MockOpening();
    profiles = _MockProfiles();
    when(opening.memberships).thenAnswer(
      (_) async => [_membership('m0', suspended: true), _membership('m1')],
    );
    // Expired data: the internet doesn't care.
    when(profiles.watchProfile).thenAnswer(
      (_) => Stream.value(
        profile.copyWith(
          activeMembershipId: 'm1',
          validity: SyncValidity(
            syncedAt: DateTime.now().subtract(const Duration(days: 30)),
            validityDays: 7,
          ),
        ),
      ),
    );
  });

  RemoteGatesCubit build() => RemoteGatesCubit(opening, profiles);

  blocTest<RemoteGatesCubit, RemoteGatesState>(
    'every gate of the active contract, by name, the blocked ones with why',
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => [
      const RemoteGatesState.loaded(
        membershipId: 'm1',
        contractName: 'Torres del Parque',
        gates: [
          RemoteGate(
            gateId: 'g-gym',
            name: 'Gimnasio',
            decision: AccessDenied(
              DenialReason.gateRestricted,
              level: RestrictionLevel.contract,
            ),
          ),
          RemoteGate(
            gateId: 'g-pool',
            name: 'Piscina',
            decision: AccessGranted(),
          ),
          RemoteGate(
            gateId: 'g-car',
            name: 'Portón vehicular',
            decision: AccessGranted(),
          ),
        ],
      ),
    ],
  );

  blocTest<RemoteGatesCubit, RemoteGatesState>(
    'nothing synced yet: empty',
    setUp: () => when(opening.memberships).thenAnswer((_) async => []),
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => [const RemoteGatesState.empty()],
  );

  blocTest<RemoteGatesCubit, RemoteGatesState>(
    "the phone can't read its data: empty",
    setUp: () => when(opening.memberships).thenThrow(StateError('db')),
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => [const RemoteGatesState.empty()],
  );
}
