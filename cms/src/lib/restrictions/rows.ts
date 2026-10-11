import type { components } from '@/lib/api/schema';

type Schemas = components['schemas'];
export type RestrictionsAtLevel = Schemas['RestrictionsAtLevelDto'];
export type EffectiveAccess = Schemas['EffectiveAccessDto'];
export type Service = Schemas['ServiceRestrictionDto']['service'];
export type Scope = 'contract' | 'unit' | 'membership';

export const SERVICES: Service[] = ['remote_open', 'ble_open'];

export type RestrictionTarget =
  { kind: 'service'; service: Service } | { kind: 'gate'; gateId: string };

/** One switch of a restrictions card: a service or a gate, at one level. */
export interface RestrictionRow {
  key: string;
  target: RestrictionTarget;
  /** The gate's name; services are labelled by the UI. */
  name?: string;
  /** Restricted at the level being edited. */
  restrictedHere: boolean;
  /** Set by a primary member from the app, not by the administration. */
  setByMember: boolean;
  /** Widest level above this one that restricts it, which this level can't undo. */
  blockedAbove: Scope | null;
}

/** For each service and gate, the widest level above that restricts it. */
export type BlockedAbove = (target: RestrictionTarget) => Scope | null;

/**
 * Builds the card's rows: both services, then every gate of the contract, with what
 * this level restricts and what a higher level already blocks.
 */
export function restrictionRows(
  gates: { id: string; name: string }[],
  here: RestrictionsAtLevel,
  blockedAbove: BlockedAbove = () => null,
): RestrictionRow[] {
  const services = SERVICES.map((service): RestrictionRow => {
    const target = { kind: 'service', service } as const;
    const own = here.services.find((r) => r.service === service);
    return {
      key: `service:${service}`,
      target,
      restrictedHere: !!own,
      setByMember: own?.createdByType === 'member',
      blockedAbove: blockedAbove(target),
    };
  });
  const gateRows = gates.map((gate): RestrictionRow => {
    const target = { kind: 'gate', gateId: gate.id } as const;
    const own = here.gates.find((r) => r.gateId === gate.id);
    return {
      key: `gate:${gate.id}`,
      target,
      name: gate.name,
      restrictedHere: !!own,
      setByMember: own?.createdByType === 'member',
      blockedAbove: blockedAbove(target),
    };
  });
  return [...services, ...gateRows];
}

/** What a unit inherits: the contract's restrictions. */
export function blockedByContract(contract: RestrictionsAtLevel): BlockedAbove {
  return (target) => {
    const restricted =
      target.kind === 'service'
        ? contract.services.some((r) => r.service === target.service)
        : contract.gates.some((r) => r.gateId === target.gateId);
    return restricted ? 'contract' : null;
  };
}

/**
 * What a member inherits, from their effective access: anything blocked at the
 * contract or unit level (the API reports the widest level).
 */
export function blockedFromAccess(access: EffectiveAccess): BlockedAbove {
  return (target) => {
    const item =
      target.kind === 'service'
        ? access.services.find((s) => s.service === target.service)
        : access.gates.find((g) => g.gateId === target.gateId);
    const scope = item?.restrictedAt ?? null;
    return scope === 'contract' || scope === 'unit' ? scope : null;
  };
}
