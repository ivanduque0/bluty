import 'package:bluty/features/opening/domain/access_decision.dart';
import 'package:bluty/features/opening/domain/access_policy.dart';
import 'package:bluty/features/opening/domain/bluetooth_gateway.dart';
import 'package:bluty/features/opening/domain/opening_membership.dart';
import 'package:bluty/features/sync/domain/sync_validity.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'nearby_accesses.freezed.dart';

/// A controller of the person's contracts, as the last sync left it.
@freezed
abstract class KnownController with _$KnownController {
  const factory KnownController({
    required String id,
    required String contractId,

    /// As the CMS shows it ("Lobby principal"); null if synced before the
    /// app knew names.
    required String? name,
    required String bleName,
    required List<String> gateIds,
  }) = _KnownController;
}

/// How close it seems, from the RSSI.
enum Signal { strong, medium, weak }

/// A gate of a controller nearby, and whether the person may open it.
@freezed
abstract class NearbyGate with _$NearbyGate {
  const factory NearbyGate({
    required String gateId,
    required String name,

    /// The membership it opens with (or the one that says why it can't).
    required String membershipId,
    required AccessDecision decision,
    @Default(GateType.unknown) GateType type,
  }) = _NearbyGate;
}

/// A controller found nearby, with its gates (frame 08).
@freezed
abstract class NearbyController with _$NearbyController {
  const factory NearbyController({
    required String controllerId,

    /// The device seen, to connect to.
    required String deviceId,
    required String? name,
    required String contractName,
    required Signal? signal,
    required List<NearbyGate> gates,
  }) = _NearbyController;
}

/// Strong from -60 dBm, medium from -75, weak below; null if unknown.
Signal? signalOf(int? rssi) => switch (rssi) {
  null => null,
  >= -60 => Signal.strong,
  >= -75 => Signal.medium,
  _ => Signal.weak,
};

/// One per device, in the order first seen: a device can be reported again
/// (on iOS first without a name, then with the scan response's). Keeps the
/// name once known and the latest signal.
List<SeenController> mergeSightings(Iterable<SeenController> sightings) {
  final merged = <String, SeenController>{};
  for (final seen in sightings) {
    final known = merged[seen.deviceId];
    merged[seen.deviceId] = known == null
        ? seen
        : known.copyWith(
            name: seen.name ?? known.name,
            rssi: seen.rssi ?? known.rssi,
          );
  }
  return merged.values.toList();
}

/// The controllers [seen] nearby that the person's contracts have, strongest
/// first, each with its gates and whether the person may open them now (the
/// offline rules). Controllers of other contracts, unknown names and gates no
/// membership knows are left out (README, "Abrir": only the gates of the
/// controllers detected).
List<NearbyController> nearbyAccesses({
  required List<SeenController> seen,
  required List<KnownController> controllers,
  required List<OpeningMembership> memberships,
  required SyncValidity validity,
  required DateTime now,
}) {
  final byName = {for (final c in controllers) c.bleName: c};
  final nearby = <(int, NearbyController)>[];
  for (final (order, sighting) in mergeSightings(seen).indexed) {
    final controller = byName[sighting.name];
    if (controller == null) continue;
    final inContract = [
      for (final m in memberships)
        if (m.contractId == controller.contractId) m,
    ];
    if (inContract.isEmpty) continue;
    final gates = [
      for (final gateId in controller.gateIds)
        ?_gate(gateId, inContract, validity, now),
    ];
    if (gates.isEmpty) continue;
    nearby.add((
      order,
      NearbyController(
        controllerId: controller.id,
        deviceId: sighting.deviceId,
        name: controller.name,
        contractName: inContract.first.contractName,
        signal: signalOf(sighting.rssi),
        gates: gates,
      ),
    ));
  }
  // Strongest first; the unknown ones last, in the order seen.
  nearby.sort((a, b) {
    final byRssi = _rank(b.$2.signal).compareTo(_rank(a.$2.signal));
    return byRssi != 0 ? byRssi : a.$1.compareTo(b.$1);
  });
  return [for (final (_, controller) in nearby) controller];
}

/// How many gates nearby the person may open now.
int openableCount(List<NearbyController> nearby) => [
  for (final controller in nearby)
    for (final gate in controller.gates)
      if (gate.decision is AccessGranted) gate,
].length;

int _rank(Signal? signal) => switch (signal) {
  Signal.strong => 3,
  Signal.medium => 2,
  Signal.weak => 1,
  null => 0,
};

/// With the first membership that may open it; if none may, the first one's
/// reason. Null if no membership knows the gate.
NearbyGate? _gate(
  String gateId,
  List<OpeningMembership> memberships,
  SyncValidity validity,
  DateTime now,
) {
  final knowing = [
    for (final m in memberships)
      if (m.gates[gateId] != null) m,
  ];
  if (knowing.isEmpty) return null;
  final decisions = [
    for (final m in knowing)
      (
        m,
        evaluateBluetoothAccess(
          membership: m,
          gateId: gateId,
          validity: validity,
          now: now,
        ),
      ),
  ];
  final (membership, decision) = decisions.firstWhere(
    (d) => d.$2 is AccessGranted,
    orElse: () => decisions.first,
  );
  return NearbyGate(
    gateId: gateId,
    name: membership.gates[gateId]!.name,
    membershipId: membership.id,
    decision: decision,
    type: membership.gates[gateId]!.type,
  );
}
