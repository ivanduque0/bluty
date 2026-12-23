import { describe, expect, it } from 'vitest';
import {
  blockedByContract,
  blockedFromAccess,
  restrictionRows,
  type RestrictionsAtLevel,
} from './rows';

const gates = [
  { id: 'g1', name: 'Main gate' },
  { id: 'g2', name: 'Pool' },
];
const none: RestrictionsAtLevel = { gates: [], services: [] };
const restriction = (createdByType: 'cms_user' | 'member' = 'cms_user') => ({
  id: 'r',
  createdByType,
  createdById: 'u',
  createdAt: '2026-10-01T00:00:00Z',
});

describe('restrictionRows', () => {
  it('lists both services, then every gate, all allowed by default', () => {
    const rows = restrictionRows(gates, none);

    expect(rows.map((row) => row.key)).toEqual([
      'service:remote_open',
      'service:ble_open',
      'gate:g1',
      'gate:g2',
    ]);
    expect(rows.every((row) => !row.restrictedHere && !row.blockedAbove)).toBe(
      true,
    );
    expect(rows[2]).toMatchObject({ name: 'Main gate' });
  });

  it('marks what this level restricts, and who set it', () => {
    const rows = restrictionRows(gates, {
      services: [{ ...restriction(), service: 'remote_open' }],
      gates: [{ ...restriction('member'), gateId: 'g2', gateName: 'Pool' }],
    });

    expect(rows[0]).toMatchObject({ restrictedHere: true, setByMember: false });
    expect(rows[1]).toMatchObject({ restrictedHere: false });
    expect(rows[3]).toMatchObject({ restrictedHere: true, setByMember: true });
  });
});

describe('blockedByContract', () => {
  it('locks, for a unit, what the contract restricts', () => {
    const rows = restrictionRows(
      gates,
      none,
      blockedByContract({
        services: [{ ...restriction(), service: 'ble_open' }],
        gates: [{ ...restriction(), gateId: 'g1', gateName: 'Main gate' }],
      }),
    );

    expect(rows.map((row) => row.blockedAbove)).toEqual([
      null,
      'contract',
      'contract',
      null,
    ]);
  });
});

describe('blockedFromAccess', () => {
  it('locks, for a member, what the contract or unit blocks, but not their own', () => {
    const rows = restrictionRows(
      gates,
      none,
      blockedFromAccess({
        services: [
          { service: 'remote_open', allowed: false, restrictedAt: 'unit' },
          { service: 'ble_open', allowed: false, restrictedAt: 'membership' },
        ],
        gates: [
          {
            gateId: 'g1',
            name: 'Main gate',
            type: 'vehicle',
            allowed: false,
            restrictedAt: 'contract',
          },
          {
            gateId: 'g2',
            name: 'Pool',
            type: 'pedestrian',
            allowed: true,
            restrictedAt: null,
          },
        ],
      }),
    );

    expect(rows.map((row) => row.blockedAbove)).toEqual([
      'unit',
      null,
      'contract',
      null,
    ]);
  });
});
