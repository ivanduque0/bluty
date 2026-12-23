import { beforeEach, describe, expect, it, vi } from 'vitest';
import { actionApi } from '@/lib/api/action-api';
import { fakeApi, formData, reply } from '@/test/fake-api';
import { deleteGate, saveGate } from './gate-actions';

vi.mock('next/cache', () => ({ refresh: vi.fn() }));
vi.mock('@/lib/api/action-api', () => ({
  actionApi: vi.fn(),
  endSession: vi.fn(() => Promise.reject(new Error('NEXT_REDIRECT'))),
}));

const contractId = 'c3a1e2f4-5b6d-4e7f-8a9b-0c1d2e3f4a5b';
const gateId = '4e6f8a0b-2c4d-4e6f-8a0b-2c4d6e8f0a1b';

function apiAnswering(result: Parameters<typeof fakeApi>[0]) {
  const api = fakeApi(result);
  vi.mocked(actionApi).mockResolvedValue(api);
  return api;
}

beforeEach(() => vi.clearAllMocks());

describe('saveGate', () => {
  it('creates a gate, or renames it when the form carries its id', async () => {
    const api = apiAnswering(reply(201, { id: gateId }));

    await saveGate(
      {},
      formData({ locale: 'es', contractId, name: 'Main gate' }),
    );
    await saveGate(
      {},
      formData({ locale: 'es', contractId, gateId, name: 'Side gate' }),
    );

    expect(api.POST).toHaveBeenCalledWith('/cms/contracts/{contractId}/gates', {
      params: { path: { contractId } },
      body: { name: 'Main gate' },
    });
    expect(api.PATCH).toHaveBeenCalledWith(
      '/cms/contracts/{contractId}/gates/{gateId}',
      { params: { path: { contractId, gateId } }, body: { name: 'Side gate' } },
    );
  });

  it('sends the type of the gate, and refuses an unknown one', async () => {
    const api = apiAnswering(reply(201, { id: gateId }));
    const save = (type: string) =>
      saveGate({}, formData({ locale: 'es', contractId, name: 'Door', type }));

    await expect(save('pedestrian')).resolves.toEqual({ saved: true });
    expect(api.POST).toHaveBeenCalledWith('/cms/contracts/{contractId}/gates', {
      params: { path: { contractId } },
      body: { name: 'Door', type: 'pedestrian' },
    });

    await expect(save('elevator')).resolves.toMatchObject({
      error: 'unavailable',
    });
    expect(api.POST).toHaveBeenCalledTimes(1);
  });

  it('allows names up to 80 characters', async () => {
    apiAnswering(reply(201, { id: gateId }));
    const name = (length: number) => 'x'.repeat(length);

    const ok = await saveGate(
      {},
      formData({ locale: 'es', contractId, name: name(80) }),
    );
    const tooLong = await saveGate(
      {},
      formData({ locale: 'es', contractId, name: name(81) }),
    );

    expect(ok).toEqual({ saved: true });
    expect(tooLong).toMatchObject({ error: 'invalid' });
  });

  it('marks a name already used in the contract', async () => {
    apiAnswering(reply(409, { code: 'GATE_NAME_TAKEN' }));

    const state = await saveGate(
      {},
      formData({ locale: 'es', contractId, name: 'Main gate' }),
    );

    expect(state).toEqual({ error: 'taken', value: 'Main gate' });
  });
});

describe('deleteGate', () => {
  it.each([
    [204, undefined],
    // A device is installed on it.
    [409, 'has_actuator'],
    [404, 'not_found'],
    [503, 'unavailable'],
  ])('maps a %i to %s', async (status, result) => {
    apiAnswering(reply(status));

    await expect(deleteGate(contractId, gateId, 'es')).resolves.toBe(result);
  });
});
