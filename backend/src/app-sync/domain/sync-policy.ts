/**
 * Without a sync for this long, the app refuses BLE opens until it syncs again: that is
 * how removals and suspensions reach users who stop connecting (docs/architecture.md, 4.2).
 */
export const BLE_SYNC_VALIDITY_DAYS = 7;

/**
 * Contracts whose controller secrets the phone may hold: those where the user has at least
 * one membership that isn't suspended. A suspended member keeps seeing their unit, but their
 * phone doesn't store keys they can't use.
 */
export function contractsWithKeys(
  memberships: readonly { suspended: boolean; contract: { id: string } }[],
): Set<string> {
  return new Set(
    memberships.filter((m) => !m.suspended).map((m) => m.contract.id),
  );
}
