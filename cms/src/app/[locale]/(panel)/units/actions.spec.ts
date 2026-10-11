import { beforeEach, describe, expect, it, vi } from 'vitest';
import { actionApi, endSession } from '@/lib/api/action-api';
import { fakeApi, formData, reply } from '@/test/fake-api';
import { deleteUnit, saveUnit } from './actions';

vi.mock('next/cache', () => ({ refresh: vi.fn() }));
vi.mock('@/lib/api/action-api', () => ({
  actionApi: vi.fn(),
  endSession: vi.fn(() => Promise.reject(new Error('NEXT_REDIRECT'))),
}));

const { refresh } = await import('next/cache');

const contractId = 'c3a1e2f4-5b6d-4e7f-8a9b-0c1d2e3f4a5b';
const unitId = '9b2c4d6e-8f0a-4b1c-9d3e-5f7a9b1c3d5e';

function apiAnswering(result: Parameters<typeof fakeApi>[0]) {
  const api = fakeApi(result);
  vi.mocked(actionApi).mockResolvedValue(api);
  return api;
}

beforeEach(() => vi.clearAllMocks());

describe('saveUnit', () => {
  it('creates a unit with the trimmed label and refreshes the list', async () => {
    const api = apiAnswering(reply(201, { id: unitId }));

    const state = await saveUnit(
      {},
      formData({ locale: 'es', contractId, name: '  Apt 4B ' }),
    );

    expect(state).toEqual({ saved: true });
    expect(api.POST).toHaveBeenCalledWith('/cms/contracts/{contractId}/units', {
      params: { path: { contractId } },
      body: { label: 'Apt 4B' },
    });
    expect(refresh).toHaveBeenCalled();
  });

  it('renames when the form carries a unit id', async () => {
    const api = apiAnswering(reply(200, { id: unitId }));

    await saveUnit(
      {},
      formData({ locale: 'es', contractId, unitId, name: 'Apt 5A' }),
    );

    expect(api.PATCH).toHaveBeenCalledWith(
      '/cms/contracts/{contractId}/units/{unitId}',
      { params: { path: { contractId, unitId } }, body: { label: 'Apt 5A' } },
    );
    expect(api.POST).not.toHaveBeenCalled();
  });

  it('rejects a blank or too long label without calling the API', async () => {
    const api = apiAnswering(reply(201, { id: unitId }));

    for (const name of ['   ', 'x'.repeat(61)]) {
      const state = await saveUnit(
        {},
        formData({ locale: 'es', contractId, name }),
      );
      expect(state).toEqual({ error: 'invalid', value: name });
    }
    expect(api.POST).not.toHaveBeenCalled();
  });

  it.each([
    [409, 'taken'],
    [404, 'not_found'],
    [500, 'unavailable'],
  ])('maps a %i to %s, keeping what was typed', async (status, error) => {
    apiAnswering(reply(status, { code: 'ANY' }));

    const state = await saveUnit(
      {},
      formData({ locale: 'es', contractId, name: 'Apt 4B' }),
    );

    expect(state).toEqual({ error, value: 'Apt 4B' });
    expect(refresh).not.toHaveBeenCalled();
  });

  it('ends the session on a 401', async () => {
    apiAnswering(reply(401));

    await expect(
      saveUnit({}, formData({ locale: 'en', contractId, name: 'Apt 4B' })),
    ).rejects.toThrow();
    expect(endSession).toHaveBeenCalledWith('en');
  });
});

describe('deleteUnit', () => {
  it('leaves reloading to the caller, which may be leaving the page', async () => {
    apiAnswering(reply(204));

    await expect(deleteUnit(contractId, unitId, 'es')).resolves.toBeUndefined();
    expect(refresh).not.toHaveBeenCalled();
  });

  it('reports a unit deleted meanwhile', async () => {
    apiAnswering(reply(404));

    await expect(deleteUnit(contractId, unitId, 'es')).resolves.toBe(
      'not_found',
    );
    expect(refresh).not.toHaveBeenCalled();
  });
});
