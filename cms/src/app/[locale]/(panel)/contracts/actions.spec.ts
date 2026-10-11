import { beforeEach, describe, expect, it, vi } from 'vitest';
import { actionApi, endSession } from '@/lib/api/action-api';
import { fakeApi, formData, reply } from '@/test/fake-api';
import { createContract, deleteContract, updateContract } from './actions';

vi.mock('next/cache', () => ({ refresh: vi.fn() }));
vi.mock('@/lib/api/action-api', () => ({
  actionApi: vi.fn(),
  // Like the real one, it never returns: it redirects to the login page.
  endSession: vi.fn(() => Promise.reject(new Error('NEXT_REDIRECT'))),
}));

const { refresh } = await import('next/cache');

const CONTRACT_ID = 'c3a1e2f4-5b6d-4e7f-8a9b-0c1d2e3f4a5b';
const valid = {
  locale: 'en',
  name: 'Torres del Parque',
  address: '',
  timezone: 'America/Caracas',
  maxPrimaryPerUnit: '2',
  maxSecondaryPerUnit: '3',
  maxEmployeePerUnit: '0',
};

function apiAnswering(result: Parameters<typeof fakeApi>[0]) {
  const api = fakeApi(result);
  vi.mocked(actionApi).mockResolvedValue(api);
  return api;
}

beforeEach(() => vi.clearAllMocks());

describe('createContract', () => {
  it('sends the parsed form and returns the new id', async () => {
    const api = apiAnswering(reply(201, { id: CONTRACT_ID }));

    const state = await createContract({}, formData(valid));

    expect(state).toEqual({ savedId: CONTRACT_ID });
    expect(api.POST).toHaveBeenCalledWith('/cms/contracts', {
      body: {
        name: 'Torres del Parque',
        // An empty address is left out rather than sent as "".
        address: undefined,
        timezone: 'America/Caracas',
        maxPrimaryPerUnit: 2,
        maxSecondaryPerUnit: 3,
        maxEmployeePerUnit: 0,
      },
    });
  });

  it('rejects invalid fields without calling the API, keeping what was typed', async () => {
    const api = apiAnswering(reply(201, { id: CONTRACT_ID }));
    const typed = {
      ...valid,
      name: 'T',
      timezone: 'Mars/Olympus',
      maxPrimaryPerUnit: '101',
      maxEmployeePerUnit: '1.5',
    };

    const state = await createContract({}, formData(typed));

    expect(state.invalid).toEqual(
      expect.arrayContaining([
        'name',
        'timezone',
        'maxPrimaryPerUnit',
        'maxEmployeePerUnit',
      ]),
    );
    expect(state.invalid).toHaveLength(4);
    expect(state.values).toMatchObject({ name: 'T' });
    expect(api.POST).not.toHaveBeenCalled();
  });

  it('marks the time zone when the API rejects it', async () => {
    apiAnswering(reply(400, { code: 'INVALID_TIME_ZONE' }));

    const state = await createContract({}, formData(valid));

    expect(state).toMatchObject({ invalid: ['timezone'] });
  });

  it('reports an unreachable API as unavailable', async () => {
    apiAnswering(new Error('ECONNREFUSED'));

    const state = await createContract({}, formData(valid));

    expect(state).toMatchObject({ error: 'unavailable' });
  });

  it('ends the session when there is none left, in the form language', async () => {
    vi.mocked(actionApi).mockResolvedValue(null);

    await expect(createContract({}, formData(valid))).rejects.toThrow();
    expect(endSession).toHaveBeenCalledWith('en');
  });

  it('ends the session when the API answers 401', async () => {
    apiAnswering(reply(401));

    await expect(createContract({}, formData(valid))).rejects.toThrow();
    expect(endSession).toHaveBeenCalledWith('en');
  });
});

describe('updateContract', () => {
  const editing = { ...valid, id: CONTRACT_ID };

  it('clears an emptied address with null and refreshes the page', async () => {
    const api = apiAnswering(reply(200, { id: CONTRACT_ID }));

    const state = await updateContract({}, formData(editing));

    expect(state).toEqual({ savedId: CONTRACT_ID });
    expect(api.PATCH).toHaveBeenCalledWith('/cms/contracts/{contractId}', {
      params: { path: { contractId: CONTRACT_ID } },
      body: expect.objectContaining({ address: null }),
    });
    expect(refresh).toHaveBeenCalled();
  });

  it('reports a contract deleted meanwhile', async () => {
    apiAnswering(reply(404, { code: 'CONTRACT_NOT_FOUND' }));

    const state = await updateContract({}, formData(editing));

    expect(state).toMatchObject({ error: 'not_found' });
    expect(refresh).not.toHaveBeenCalled();
  });
});

describe('deleteContract', () => {
  it('returns nothing when it worked', async () => {
    apiAnswering(reply(204));

    await expect(deleteContract(CONTRACT_ID, 'es')).resolves.toBeUndefined();
  });

  it.each([
    [404, 'not_found'],
    [500, 'unavailable'],
  ])('maps a %i to %s', async (status, error) => {
    apiAnswering(reply(status));

    await expect(deleteContract(CONTRACT_ID, 'es')).resolves.toBe(error);
  });
});
