import { beforeEach, describe, expect, it, vi } from 'vitest';
import { actionApi, endSession } from '@/lib/api/action-api';
import { fakeApi, reply } from '@/test/fake-api';
import {
  loadMemberRestrictions,
  setRestriction,
  type RestrictionLevel,
} from './actions';

vi.mock('next/cache', () => ({ refresh: vi.fn() }));
vi.mock('@/lib/api/action-api', () => ({
  actionApi: vi.fn(),
  endSession: vi.fn(() => Promise.reject(new Error('NEXT_REDIRECT'))),
}));

const { refresh } = await import('next/cache');

const contractId = 'c1';
const unitId = 'u1';
const membershipId = 'm1';

function apiAnswering(result: Parameters<typeof fakeApi>[0]) {
  const api = fakeApi(result);
  vi.mocked(actionApi).mockResolvedValue(api);
  return api;
}

beforeEach(() => vi.clearAllMocks());

describe('setRestriction', () => {
  const levels: [RestrictionLevel, string, Record<string, string>][] = [
    [
      { scope: 'contract', contractId },
      '/cms/contracts/{contractId}',
      { contractId },
    ],
    [
      { scope: 'unit', contractId, unitId },
      '/cms/contracts/{contractId}/units/{unitId}',
      { contractId, unitId },
    ],
    [
      { scope: 'membership', contractId, unitId, membershipId },
      '/cms/contracts/{contractId}/units/{unitId}/members/{membershipId}',
      { contractId, unitId, membershipId },
    ],
  ];

  it.each(levels)('restricts a gate at %o', async (level, prefix, ids) => {
    const api = apiAnswering(reply(204));

    await expect(
      setRestriction(level, { kind: 'gate', gateId: 'g1' }, true, 'es'),
    ).resolves.toBeUndefined();
    expect(api.PUT).toHaveBeenCalledWith(
      `${prefix}/restrictions/gates/{gateId}`,
      {
        params: { path: { ...ids, gateId: 'g1' } },
      },
    );
    expect(refresh).toHaveBeenCalled();
  });

  it.each(levels)('lifts a service at %o', async (level, prefix, ids) => {
    const api = apiAnswering(reply(204));

    await setRestriction(
      level,
      { kind: 'service', service: 'remote_open' },
      false,
      'es',
    );
    expect(api.DELETE).toHaveBeenCalledWith(
      `${prefix}/restrictions/services/{service}`,
      { params: { path: { ...ids, service: 'remote_open' } } },
    );
    expect(api.PUT).not.toHaveBeenCalled();
  });

  it('treats lifting a restriction someone already lifted as done', async () => {
    apiAnswering(reply(404, { code: 'RESTRICTION_NOT_FOUND' }));

    await expect(
      setRestriction(
        { scope: 'contract', contractId },
        { kind: 'gate', gateId: 'g1' },
        false,
        'es',
      ),
    ).resolves.toBeUndefined();
    expect(refresh).toHaveBeenCalled();
  });

  it('reports a gate (or level) deleted meanwhile', async () => {
    apiAnswering(reply(404, { code: 'GATE_NOT_FOUND' }));

    await expect(
      setRestriction(
        { scope: 'contract', contractId },
        { kind: 'gate', gateId: 'g1' },
        true,
        'es',
      ),
    ).resolves.toBe('not_found');
    expect(refresh).not.toHaveBeenCalled();
  });

  it('ends the session on a 401', async () => {
    apiAnswering(reply(401));

    await expect(
      setRestriction(
        { scope: 'contract', contractId },
        { kind: 'gate', gateId: 'g1' },
        true,
        'en',
      ),
    ).rejects.toThrow();
    expect(endSession).toHaveBeenCalledWith('en');
  });
});

describe('loadMemberRestrictions', () => {
  const ids = { contractId, unitId, membershipId };

  it('loads gates, own restrictions and effective access together', async () => {
    const api = fakeApi(reply(200, { some: 'data' }));
    vi.mocked(actionApi).mockResolvedValue(api);

    const result = await loadMemberRestrictions(ids, 'es');

    expect(result).toEqual({
      gates: { some: 'data' },
      here: { some: 'data' },
      access: { some: 'data' },
    });
    expect(api.GET).toHaveBeenCalledWith(
      '/cms/contracts/{contractId}/units/{unitId}/members/{membershipId}/access',
      { params: { path: ids } },
    );
  });

  it('reports a member removed meanwhile', async () => {
    apiAnswering(reply(404));

    await expect(loadMemberRestrictions(ids, 'es')).resolves.toEqual({
      error: 'not_found',
    });
  });
});
