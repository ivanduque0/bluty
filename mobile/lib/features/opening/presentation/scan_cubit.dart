import 'dart:async';

import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/domain/bluetooth_gateway.dart';
import 'package:bluty/features/opening/domain/nearby_accesses.dart';
import 'package:bluty/features/opening/domain/opening_repository.dart';
import 'package:bluty/features/sync/domain/sync_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'scan_cubit.freezed.dart';

enum ScanPhase {
  /// "Buscando accesos cercanos…" (frame 07).
  scanning,

  /// Controllers of the person's contracts nearby (frame 08); the list keeps
  /// updating until the scan ends.
  found,

  /// The scan ended without any (frame 09).
  none,
}

@freezed
abstract class ScanState with _$ScanState {
  const factory ScanState({
    @Default(ScanPhase.scanning) ScanPhase phase,
    @Default(<NearbyController>[]) List<NearbyController> nearby,
  }) = _ScanState;
}

/// Looks for the controllers of the person's contracts for
/// [BlutyBle.scanTimeout], with what the last sync left on the phone: no
/// internet needed.
@injectable
class ScanCubit extends Cubit<ScanState> {
  ScanCubit(this._bluetooth, this._opening, this._sync)
    : super(const ScanState());

  final BluetoothGateway _bluetooth;
  final OpeningRepository _opening;
  final SyncRepository _sync;

  StreamSubscription<SeenController>? _scan;
  Completer<void>? _done;

  /// The latest search: an earlier one still getting ready gives up.
  int _search = 0;

  /// What the latest search saw, to check the gates again later.
  List<SeenController> _seen = [];

  /// Searches from scratch ("Buscar de nuevo" too); completes when the
  /// search ends or is stopped.
  Future<void> start() async {
    final search = ++_search;
    bool superseded() => isClosed || search != _search;

    await _stop();
    if (superseded()) return;
    emit(const ScanState());

    final validity = await _sync.validity();
    if (superseded()) return;
    // Never synced: it knows no controller.
    if (validity == null) return emit(const ScanState(phase: ScanPhase.none));
    final memberships = await _opening.memberships();
    final controllers = await _opening.controllers();
    if (superseded()) return;

    final seen = _seen = <SeenController>[];
    final done = _done = Completer<void>();
    _scan = _bluetooth
        .scan(timeout: BlutyBle.scanTimeout)
        .listen(
          (sighting) {
            if (isClosed) return;
            seen.add(sighting);
            final nearby = nearbyAccesses(
              seen: seen,
              controllers: controllers,
              memberships: memberships,
              validity: validity,
              now: DateTime.now(),
            );
            if (nearby.isNotEmpty) {
              emit(ScanState(phase: ScanPhase.found, nearby: nearby));
            }
          },
          // A failure to start ends the scan, as the timeout does: the gateway
          // closes the stream after it.
          onError: (Object _) {},
          onDone: () {
            // Ended: nothing left to stop.
            if (identical(_done, done)) {
              _scan = null;
              _done = null;
            }
            if (!isClosed && state.phase == ScanPhase.scanning) {
              emit(const ScanState(phase: ScanPhase.none));
            }
            if (!done.isCompleted) done.complete();
          },
        );
    await done.future;
  }

  /// The gates found, checked again with what the phone knows now (back
  /// from an opening: a window may have started, a sync may have run), for
  /// the controllers already seen.
  Future<void> reevaluate() async {
    if (state.phase != ScanPhase.found) return;
    final validity = await _sync.validity();
    final memberships = await _opening.memberships();
    final controllers = await _opening.controllers();
    if (isClosed) return;
    final nearby = validity == null
        ? const <NearbyController>[]
        : nearbyAccesses(
            seen: _seen,
            controllers: controllers,
            memberships: memberships,
            validity: validity,
            now: DateTime.now(),
          );
    emit(
      nearby.isEmpty
          ? const ScanState(phase: ScanPhase.none)
          : ScanState(phase: ScanPhase.found, nearby: nearby),
    );
  }

  /// Stops the search under way, if any ("Cancelar", a new search).
  Future<void> _stop() async {
    final done = _done;
    _done = null;
    await _scan?.cancel();
    _scan = null;
    if (done != null && !done.isCompleted) done.complete();
  }

  @override
  Future<void> close() async {
    await _stop();
    await super.close();
  }
}
