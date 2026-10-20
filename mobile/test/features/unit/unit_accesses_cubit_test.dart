import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bluty/core/result.dart';
import 'package:bluty/features/unit/domain/unit_access.dart';
import 'package:bluty/features/unit/domain/unit_failure.dart';
import 'package:bluty/features/unit/domain/unit_repository.dart';
import 'package:bluty/features/unit/presentation/unit_accesses_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockUnits extends Mock implements UnitRepository;

UnitAccess _access(String id) => UnitAccess(
  id: id,
  personName: 'Luisa Rojas',
  phone: '+584243001122',
  gateName: 'Portón vehicular',
  direction: AccessDirection.entry,
  channel: AccessChannel.bluetooth,
  result: AccessResult.granted,
  reason: null,
  occurredAt: DateTime(2026, 10, 19, 18, 42),
);

final _first = AccessPage(
  items: [_access('e1'), _access('e2')],
  nextCursor: 'c2',
);
final _second = AccessPage(items: [_access('e3')], nextCursor: null);

void main() {
  late _MockUnits units;

  setUpAll(() => registerFallbackValue(const AccessFilters()));

  setUp(() => units = _MockUnits());

  void pageReturns(
    Result<AccessPage, UnitFailure> result, {
    AccessFilters filters = const AccessFilters(),
    String? cursor,
  }) => when(
    () => units.accesses(
      contractId: 'c1',
      unitId: 'un1',
      filters: filters,
      cursor: cursor,
    ),
  ).thenAnswer((_) async => result);

  UnitAccessesCubit build() => UnitAccessesCubit(units);

  final loaded = UnitAccessesState(
    status: AccessesStatus.loaded,
    items: _first.items,
    nextCursor: 'c2',
  );

  blocTest<UnitAccessesCubit, UnitAccessesState>(
    'loads the newest first page of the unit',
    setUp: () => pageReturns(Result.ok(_first)),
    build: build,
    act: (cubit) => cubit.start(contractId: 'c1', unitId: 'un1'),
    expect: () => [loaded],
  );

  blocTest<UnitAccessesCubit, UnitAccessesState>(
    "says why it couldn't load, and retries",
    setUp: () => pageReturns(const Result.failure(UnitFailure.offline)),
    build: build,
    act: (cubit) async {
      await cubit.start(contractId: 'c1', unitId: 'un1');
      pageReturns(Result.ok(_first));
      await cubit.retry();
    },
    expect: () => [
      const UnitAccessesState(
        status: AccessesStatus.failed,
        failure: UnitFailure.offline,
      ),
      const UnitAccessesState(),
      loaded,
    ],
  );

  group('more as it scrolls', () {
    blocTest<UnitAccessesCubit, UnitAccessesState>(
      'adds the next page, until there are no more',
      setUp: () {
        pageReturns(Result.ok(_first));
        pageReturns(Result.ok(_second), cursor: 'c2');
      },
      build: build,
      act: (cubit) async {
        await cubit.start(contractId: 'c1', unitId: 'un1');
        await cubit.loadMore();
        await cubit.loadMore();
      },
      skip: 1,
      expect: () => [
        loaded.copyWith(loadingMore: true),
        loaded.copyWith(
          items: [..._first.items, ..._second.items],
          nextCursor: null,
        ),
      ],
      verify: (_) => verify(
        () => units.accesses(
          contractId: 'c1',
          unitId: 'un1',
          filters: const AccessFilters(),
          cursor: 'c2',
        ),
      ).called(1),
    );

    blocTest<UnitAccessesCubit, UnitAccessesState>(
      'asks once while a page is coming',
      setUp: () {
        pageReturns(Result.ok(_first));
        pageReturns(Result.ok(_second), cursor: 'c2');
      },
      build: build,
      act: (cubit) async {
        await cubit.start(contractId: 'c1', unitId: 'un1');
        await Future.wait([cubit.loadMore(), cubit.loadMore()]);
      },
      verify: (_) => verify(
        () => units.accesses(
          contractId: 'c1',
          unitId: 'un1',
          filters: const AccessFilters(),
          cursor: 'c2',
        ),
      ).called(1),
    );

    blocTest<UnitAccessesCubit, UnitAccessesState>(
      'a page that fails keeps what is shown, and can be retried',
      setUp: () {
        pageReturns(Result.ok(_first));
        pageReturns(const Result.failure(UnitFailure.offline), cursor: 'c2');
      },
      build: build,
      act: (cubit) async {
        await cubit.start(contractId: 'c1', unitId: 'un1');
        await cubit.loadMore();
        pageReturns(Result.ok(_second), cursor: 'c2');
        await cubit.loadMore();
      },
      skip: 2,
      expect: () => [
        loaded.copyWith(moreFailed: true),
        loaded.copyWith(loadingMore: true),
        loaded.copyWith(
          items: [..._first.items, ..._second.items],
          nextCursor: null,
        ),
      ],
    );
  });

  group('filters', () {
    const denied = AccessFilters(result: AccessResult.denied, gateId: 'g1');

    blocTest<UnitAccessesCubit, UnitAccessesState>(
      'applied from the sheet, reloads from the first page',
      setUp: () {
        pageReturns(Result.ok(_first));
        pageReturns(Result.ok(_second), filters: denied);
      },
      build: build,
      act: (cubit) async {
        await cubit.start(contractId: 'c1', unitId: 'un1');
        await cubit.applyFilters(denied);
      },
      skip: 1,
      expect: () => [
        const UnitAccessesState(filters: denied),
        UnitAccessesState(
          status: AccessesStatus.loaded,
          items: _second.items,
          filters: denied,
        ),
      ],
    );

    blocTest<UnitAccessesCubit, UnitAccessesState>(
      'the search keeps the sheet filters, and searches from 2 characters',
      setUp: () {
        pageReturns(Result.ok(_first));
        pageReturns(Result.ok(_first), filters: denied);
        pageReturns(Result.ok(_second), filters: denied.copyWith(search: 'Lu'));
      },
      build: build,
      act: (cubit) async {
        await cubit.start(contractId: 'c1', unitId: 'un1');
        await cubit.applyFilters(denied);
        await cubit.searchChanged('L');
        await cubit.searchChanged('Lu');
        await cubit.searchChanged(' Lu ');
      },
      verify: (cubit) {
        expect(cubit.state.items, _second.items);
        verify(
          () => units.accesses(
            contractId: 'c1',
            unitId: 'un1',
            filters: denied.copyWith(search: 'Lu'),
          ),
        ).called(1);
        verifyNever(
          () => units.accesses(
            contractId: 'c1',
            unitId: 'un1',
            filters: denied.copyWith(search: 'L'),
          ),
        );
      },
    );

    blocTest<UnitAccessesCubit, UnitAccessesState>(
      "an answer for filters no longer chosen isn't shown",
      setUp: () {
        final slow = Completer<Result<AccessPage, UnitFailure>>();
        when(
          () => units.accesses(
            contractId: 'c1',
            unitId: 'un1',
            filters: const AccessFilters(),
          ),
        ).thenAnswer((_) => slow.future);
        pageReturns(Result.ok(_second), filters: denied);
        Future<void>.delayed(
          const Duration(milliseconds: 10),
          () => slow.complete(Result.ok(_first)),
        );
      },
      build: build,
      act: (cubit) async {
        unawaited(cubit.start(contractId: 'c1', unitId: 'un1'));
        await cubit.applyFilters(denied);
        await Future<void>.delayed(const Duration(milliseconds: 20));
      },
      verify: (cubit) => expect(cubit.state.items, _second.items),
    );
  });

  blocTest<UnitAccessesCubit, UnitAccessesState>(
    'a refresh that fails while more was loading says so, and more can '
    'still be loaded',
    setUp: () {
      pageReturns(Result.ok(_first));
      when(
        () => units.accesses(
          contractId: 'c1',
          unitId: 'un1',
          filters: const AccessFilters(),
          cursor: 'c2',
        ),
      ).thenAnswer((_) => Completer<Result<AccessPage, UnitFailure>>().future);
    },
    build: build,
    act: (cubit) async {
      await cubit.start(contractId: 'c1', unitId: 'un1');
      unawaited(cubit.loadMore());
      pageReturns(const Result.failure(UnitFailure.offline));
      await cubit.refresh();
    },
    verify: (cubit) {
      expect(cubit.state.items, _first.items);
      expect(cubit.state.loadingMore, isFalse);
      expect(cubit.state.refreshFailed, isTrue);
    },
  );

  blocTest<UnitAccessesCubit, UnitAccessesState>(
    'a refresh after a failed one starts without the failure',
    setUp: () => pageReturns(Result.ok(_first)),
    build: build,
    seed: () => UnitAccessesState(
      status: AccessesStatus.loaded,
      items: _first.items,
      nextCursor: 'c2',
      refreshFailed: true,
    ),
    act: (cubit) async {
      await cubit.start(contractId: 'c1', unitId: 'un1');
      await cubit.refresh();
    },
    verify: (cubit) => expect(cubit.state.refreshFailed, isFalse),
  );

  blocTest<UnitAccessesCubit, UnitAccessesState>(
    'pulling down refreshes without hiding the log',
    setUp: () => pageReturns(Result.ok(_first)),
    build: build,
    act: (cubit) async {
      await cubit.start(contractId: 'c1', unitId: 'un1');
      pageReturns(Result.ok(_second));
      await cubit.refresh();
    },
    skip: 1,
    expect: () => [
      UnitAccessesState(status: AccessesStatus.loaded, items: _second.items),
    ],
  );
}
