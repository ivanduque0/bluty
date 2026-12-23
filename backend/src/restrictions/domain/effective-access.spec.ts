import type {
  RestrictionScope,
  Restrictions,
  Service,
} from '../../access/domain/access-policy.js';
import { effectiveAccess } from './effective-access.js';

const gates = [
  { id: 'main', name: 'Main gate', type: 'vehicle' as const },
  { id: 'pedestrian', name: 'Pedestrian door', type: 'pedestrian' as const },
];

function restrictions(input: {
  gateIds?: Partial<Record<RestrictionScope, string[]>>;
  services?: Partial<Record<RestrictionScope, Service[]>>;
}): Restrictions {
  const scoped = <T>(values: Partial<Record<RestrictionScope, T[]>> = {}) => ({
    contract: new Set(values.contract ?? []),
    unit: new Set(values.unit ?? []),
    membership: new Set(values.membership ?? []),
  });
  return { gateIds: scoped(input.gateIds), services: scoped(input.services) };
}

describe('effectiveAccess', () => {
  it('allows every gate and service when nothing is restricted', () => {
    const access = effectiveAccess(gates, restrictions({}));

    expect(
      access.gates.every((g) => g.allowed && g.restrictedAt === null),
    ).toBe(true);
    expect(access.services).toEqual([
      { service: 'remote_open', allowed: true, restrictedAt: null },
      { service: 'ble_open', allowed: true, restrictedAt: null },
    ]);
  });

  it('reports the level that blocks each item, the widest when several do', () => {
    const access = effectiveAccess(
      gates,
      restrictions({
        gateIds: { unit: ['main'], membership: ['main', 'pedestrian'] },
        services: { contract: ['remote_open'] },
      }),
    );

    expect(access.gates).toEqual([
      {
        gateId: 'main',
        name: 'Main gate',
        type: 'vehicle',
        allowed: false,
        restrictedAt: 'unit',
      },
      {
        gateId: 'pedestrian',
        name: 'Pedestrian door',
        type: 'pedestrian',
        allowed: false,
        restrictedAt: 'membership',
      },
    ]);
    expect(access.services).toEqual([
      { service: 'remote_open', allowed: false, restrictedAt: 'contract' },
      { service: 'ble_open', allowed: true, restrictedAt: null },
    ]);
  });
});
