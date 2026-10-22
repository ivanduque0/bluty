import { beforeEach, describe, expect, it, vi } from 'vitest';
import { actionApi, endSession } from '@/lib/api/action-api';
import { fakeApi, formData, reply } from '@/test/fake-api';
import {
  deleteController,
  getProvisioning,
  linkActuator,
  rotateLinkKey,
  rotateSecret,
  saveActuator,
  saveController,
} from './actions';

vi.mock('next/cache', () => ({ refresh: vi.fn() }));
vi.mock('@/lib/api/action-api', () => ({
  actionApi: vi.fn(),
  endSession: vi.fn(() => Promise.reject(new Error('NEXT_REDIRECT'))),
}));

const { refresh } = await import('next/cache');

const contractId = 'c3a1e2f4-5b6d-4e7f-8a9b-0c1d2e3f4a5b';
const controllerId = '3f2a9c1d-4e5b-4c6d-8e7f-9a0b1c2d3e4f';
const actuatorId = '7d1e3f5a-9b2c-4d6e-8f0a-1b3c5d7e9f2a';
const gateId = '5e7a9c1d-3f2b-4a6c-8d0e-2f4a6c8e0b1d';
const controller = {
  locale: 'es',
  contractId,
  name: ' Lobby ',
  description: '',
  ipAddress: ' 192.168.1.10 ',
  connectivity: 'online',
};

function apiAnswering(result: Parameters<typeof fakeApi>[0]) {
  const api = fakeApi(result);
  vi.mocked(actionApi).mockResolvedValue(api);
  return api;
}

beforeEach(() => vi.clearAllMocks());

describe('saveController', () => {
  it('registers a controller and returns its one-time secret', async () => {
    const api = apiAnswering(
      reply(201, { id: controllerId, secret: 's3cr3t' }),
    );

    const state = await saveController({}, formData(controller));

    expect(state).toEqual({ saved: true, secret: 's3cr3t' });
    expect(api.POST).toHaveBeenCalledWith(
      '/cms/contracts/{contractId}/controllers',
      {
        params: { path: { contractId } },
        body: {
          name: 'Lobby',
          // Empty notes are cleared rather than sent as "".
          description: null,
          ipAddress: '192.168.1.10',
          connectivity: 'online',
        },
      },
    );
    expect(refresh).toHaveBeenCalled();
  });

  it('edits when the form carries the controller id', async () => {
    const api = apiAnswering(reply(200, { id: controllerId }));

    const state = await saveController(
      {},
      formData({ ...controller, controllerId, description: 'Panel' }),
    );

    expect(state).toEqual({ saved: true });
    expect(api.PATCH).toHaveBeenCalledWith(
      '/cms/contracts/{contractId}/controllers/{controllerId}',
      expect.objectContaining({
        params: { path: { contractId, controllerId } },
        body: expect.objectContaining({ description: 'Panel' }),
      }),
    );
  });

  it('rejects invalid fields without calling the API', async () => {
    const api = apiAnswering(reply(201, {}));

    const state = await saveController(
      {},
      formData({
        ...controller,
        name: 'L',
        ipAddress: '300.1.1.1',
        connectivity: 'wifi',
      }),
    );

    expect(state.invalid).toEqual(
      expect.arrayContaining(['name', 'ipAddress', 'connectivity']),
    );
    expect(api.POST).not.toHaveBeenCalled();
  });

  it.each([
    ['CONTROLLER_NAME_TAKEN', 409, { taken: ['name'] }],
    ['IP_ADDRESS_TAKEN', 409, { taken: ['ipAddress'] }],
    ['CONTRACT_NOT_FOUND', 404, { error: 'not_found' }],
  ])('maps %s', async (code, status, expected) => {
    apiAnswering(reply(status, { code }));

    await expect(saveController({}, formData(controller))).resolves.toEqual(
      expected,
    );
  });

  it('ends the session on a 401', async () => {
    apiAnswering(reply(401));

    await expect(saveController({}, formData(controller))).rejects.toThrow();
    expect(endSession).toHaveBeenCalledWith('es');
  });

  it('falls back to English, the default language, when the form has no locale', async () => {
    apiAnswering(reply(401));
    await expect(
      saveController({}, formData({ ...controller, locale: '' })),
    ).rejects.toThrow();
    expect(endSession).toHaveBeenCalledWith('en');
  });
});

describe('controller secrets and links', () => {
  const ids = { contractId, controllerId };

  it('returns a rotated secret', async () => {
    apiAnswering(reply(201, { secret: 'n3w' }));

    await expect(rotateSecret(ids, 'es')).resolves.toEqual({ secret: 'n3w' });
  });

  it('returns the key of a new link, and of a rotated one', async () => {
    const api = apiAnswering(reply(201, { localKey: 'k3y' }));
    const link = { ...ids, actuatorId };

    await expect(linkActuator(link, 'es')).resolves.toEqual({
      localKey: 'k3y',
    });
    await expect(rotateLinkKey(link, 'es')).resolves.toEqual({
      localKey: 'k3y',
    });
    expect(api.POST).toHaveBeenCalledWith(
      '/cms/contracts/{contractId}/controllers/{controllerId}/actuators/{actuatorId}/rotate-key',
      { params: { path: link } },
    );
  });

  it('reports a link made meanwhile, whose key can only be rotated', async () => {
    apiAnswering(reply(409, { code: 'DEVICE_LINK_EXISTS' }));

    await expect(linkActuator({ ...ids, actuatorId }, 'es')).resolves.toEqual({
      error: 'already_linked',
    });
    expect(refresh).toHaveBeenCalled();
  });

  it('deletes a controller', async () => {
    apiAnswering(reply(204));

    await expect(deleteController(ids, 'es')).resolves.toBeUndefined();
  });
});

describe('getProvisioning', () => {
  const ids = { contractId, controllerId };
  const data = { controllerId, secret: 's3cr3t', gateIds: [gateId] };

  it('sends the password and returns the provisioning data, changing nothing', async () => {
    const api = apiAnswering(reply(200, data));

    await expect(getProvisioning(ids, 'my password', 'es')).resolves.toEqual({
      data,
    });
    expect(api.POST).toHaveBeenCalledWith(
      '/cms/contracts/{contractId}/controllers/{controllerId}/provisioning',
      { params: { path: ids }, body: { currentPassword: 'my password' } },
    );
    expect(refresh).not.toHaveBeenCalled();
  });

  it('maps a wrong password, the rate limit and a missing controller', async () => {
    apiAnswering(reply(400, { code: 'WRONG_CURRENT_PASSWORD' }));
    await expect(getProvisioning(ids, 'nope', 'es')).resolves.toEqual({
      error: 'wrong_password',
    });

    apiAnswering(reply(429));
    await expect(getProvisioning(ids, 'nope', 'es')).resolves.toEqual({
      error: 'rate_limited',
    });

    apiAnswering(reply(404, { code: 'CONTROLLER_NOT_FOUND' }));
    await expect(getProvisioning(ids, 'pw', 'es')).resolves.toEqual({
      error: 'not_found',
    });
  });

  it('reports anything else, a network error included, as unavailable', async () => {
    apiAnswering(reply(400, { code: 'VALIDATION_FAILED' }));
    await expect(getProvisioning(ids, 'pw', 'es')).resolves.toEqual({
      error: 'unavailable',
    });

    apiAnswering(new Error('offline'));
    await expect(getProvisioning(ids, 'pw', 'es')).resolves.toEqual({
      error: 'unavailable',
    });
  });

  it('ends the session on a 401', async () => {
    apiAnswering(reply(401));

    await expect(getProvisioning(ids, 'pw', 'es')).rejects.toThrow(
      'NEXT_REDIRECT',
    );
    expect(endSession).toHaveBeenCalledWith('es');
  });
});

describe('saveActuator', () => {
  const fields = {
    locale: 'es',
    contractId,
    gateId,
    ipAddress: '192.168.1.20',
  };

  it('installs an actuator on a gate', async () => {
    const api = apiAnswering(reply(201, { id: actuatorId }));

    await expect(saveActuator({}, formData(fields))).resolves.toEqual({
      saved: true,
    });
    expect(api.POST).toHaveBeenCalledWith(
      '/cms/contracts/{contractId}/actuators',
      {
        params: { path: { contractId } },
        body: { gateId, ipAddress: '192.168.1.20' },
      },
    );
  });

  it('only changes the IP of an installed one', async () => {
    const api = apiAnswering(reply(200, { id: actuatorId }));

    await saveActuator({}, formData({ ...fields, gateId: '', actuatorId }));

    expect(api.PATCH).toHaveBeenCalledWith(
      '/cms/contracts/{contractId}/actuators/{actuatorId}',
      {
        params: { path: { contractId, actuatorId } },
        body: { ipAddress: '192.168.1.20' },
      },
    );
  });

  it('requires a gate and a valid IP when installing', async () => {
    const state = await saveActuator(
      {},
      formData({ ...fields, gateId: '', ipAddress: '192.168.1' }),
    );

    expect(state).toEqual({ invalid: ['ipAddress', 'gateId'] });
  });

  it.each([
    ['GATE_ALREADY_HAS_ACTUATOR', { taken: ['gateId'] }],
    ['IP_ADDRESS_TAKEN', { taken: ['ipAddress'] }],
  ])('maps %s', async (code, expected) => {
    apiAnswering(reply(409, { code }));

    await expect(saveActuator({}, formData(fields))).resolves.toEqual(expected);
  });
});
