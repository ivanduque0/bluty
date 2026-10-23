import { beforeEach, describe, expect, it, vi } from 'vitest';
import { actionApi, endSession } from '@/lib/api/action-api';
import { fakeApi, formData, reply } from '@/test/fake-api';
import {
  deleteController,
  deleteNetwork,
  getActuatorProvisioning,
  getNetworkPassword,
  getProvisioning,
  linkActuator,
  saveNetwork,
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
const networkId = '9b4d2f6a-1c3e-4a5b-8d7f-0e2a4c6b8d1f';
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

  it('sends the chosen network, and "no network" as null', async () => {
    const api = apiAnswering(reply(201, { id: controllerId, secret: 's' }));

    await saveController({}, formData({ ...controller, networkId }));
    await saveController({}, formData({ ...controller, networkId: '' }));

    expect(api.POST).toHaveBeenNthCalledWith(
      1,
      '/cms/contracts/{contractId}/controllers',
      expect.objectContaining({ body: expect.objectContaining({ networkId }) }),
    );
    expect(api.POST).toHaveBeenNthCalledWith(
      2,
      '/cms/contracts/{contractId}/controllers',
      expect.objectContaining({
        body: expect.objectContaining({ networkId: null }),
      }),
    );
  });

  it('rejects a network that is not an id without calling the API', async () => {
    const api = apiAnswering(reply(201, {}));

    const state = await saveController(
      {},
      formData({ ...controller, networkId: 'nope' }),
    );

    expect(state).toEqual({ invalid: ['networkId'] });
    expect(api.POST).not.toHaveBeenCalled();
  });

  it.each([
    ['IP_OUTSIDE_NETWORK', 400, { outside: true }],
    ['NETWORK_NOT_FOUND', 404, { network: 'not_found' }],
    ['DEVICE_LINKED_IN_NETWORK', 409, { network: 'linked' }],
  ])('maps %s to the network fields', async (code, status, expected) => {
    apiAnswering(reply(status, { code }));

    await expect(
      saveController({}, formData({ ...controller, networkId })),
    ).resolves.toEqual(expected);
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

  it.each([
    ['DIFFERENT_NETWORK', 'different_network'],
    ['DEVICE_WITHOUT_NETWORK', 'without_network'],
  ])('maps %s when linking', async (code, error) => {
    apiAnswering(reply(409, { code }));

    await expect(linkActuator({ ...ids, actuatorId }, 'es')).resolves.toEqual({
      error,
    });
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
  const data = {
    controllerId,
    secret: 's3cr3t',
    gateIds: [gateId],
    ipAddress: '192.168.1.10',
    network: {
      ssid: 'bluty',
      password: 'wifi-pass',
      netmask: '255.255.255.0',
      gateway: '192.168.1.1',
    },
    actuators: [
      { actuatorId, gateId, ipAddress: '192.168.1.20', localKey: 'k3y' },
    ],
  };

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

  it('maps a controller without a network', async () => {
    apiAnswering(reply(409, { code: 'DEVICE_WITHOUT_NETWORK' }));

    await expect(getProvisioning(ids, 'pw', 'es')).resolves.toEqual({
      error: 'without_network',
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

  it('sends the chosen network, and "no network" as null', async () => {
    const api = apiAnswering(reply(200, { id: actuatorId }));

    await saveActuator({}, formData({ ...fields, networkId }));
    await saveActuator(
      {},
      formData({ ...fields, gateId: '', actuatorId, networkId: '' }),
    );

    expect(api.POST).toHaveBeenCalledWith(
      '/cms/contracts/{contractId}/actuators',
      {
        params: { path: { contractId } },
        body: { gateId, ipAddress: '192.168.1.20', networkId },
      },
    );
    expect(api.PATCH).toHaveBeenCalledWith(
      '/cms/contracts/{contractId}/actuators/{actuatorId}',
      {
        params: { path: { contractId, actuatorId } },
        body: { ipAddress: '192.168.1.20', networkId: null },
      },
    );
  });

  it.each([
    ['IP_OUTSIDE_NETWORK', 400, { outside: true }],
    ['NETWORK_NOT_FOUND', 404, { network: 'not_found' }],
    ['DEVICE_LINKED_IN_NETWORK', 409, { network: 'linked' }],
  ])('maps %s to the network fields', async (code, status, expected) => {
    apiAnswering(reply(status, { code }));

    await expect(
      saveActuator({}, formData({ ...fields, networkId })),
    ).resolves.toEqual(expected);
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

describe('getActuatorProvisioning', () => {
  const ids = { contractId, actuatorId };
  const data = {
    actuatorId,
    ipAddress: '192.168.1.20',
    network: {
      ssid: 'bluty',
      password: 'wifi-pass',
      netmask: '255.255.255.0',
      gateway: '192.168.1.1',
    },
    controllers: [{ controllerId, ipAddress: '192.168.1.10', localKey: 'k3y' }],
  };

  it('sends the password and returns the provisioning data, changing nothing', async () => {
    const api = apiAnswering(reply(200, data));

    await expect(
      getActuatorProvisioning(ids, 'my password', 'es'),
    ).resolves.toEqual({ data });
    expect(api.POST).toHaveBeenCalledWith(
      '/cms/contracts/{contractId}/actuators/{actuatorId}/provisioning',
      { params: { path: ids }, body: { currentPassword: 'my password' } },
    );
    expect(refresh).not.toHaveBeenCalled();
  });

  it.each([
    [400, 'WRONG_CURRENT_PASSWORD', 'wrong_password'],
    [429, undefined, 'rate_limited'],
    [409, 'DEVICE_WITHOUT_NETWORK', 'without_network'],
    [404, 'ACTUATOR_NOT_FOUND', 'not_found'],
  ])('maps a %i %s', async (status, code, error) => {
    apiAnswering(reply(status, code ? { code } : undefined));

    await expect(getActuatorProvisioning(ids, 'pw', 'es')).resolves.toEqual({
      error,
    });
  });

  it('ends the session on a 401', async () => {
    apiAnswering(reply(401));

    await expect(getActuatorProvisioning(ids, 'pw', 'es')).rejects.toThrow(
      'NEXT_REDIRECT',
    );
  });
});

describe('saveNetwork', () => {
  const fields = {
    locale: 'es',
    contractId,
    name: ' Edificio ',
    ssid: 'bluty building',
    password: 'correct horse',
    netmask: '255.255.255.0',
    gateway: ' 192.168.1.1 ',
  };
  const body = {
    name: 'Edificio',
    ssid: 'bluty building',
    password: 'correct horse',
    netmask: '255.255.255.0',
    gateway: '192.168.1.1',
  };

  it('adds a network', async () => {
    const api = apiAnswering(reply(201, { id: networkId }));

    await expect(saveNetwork({}, formData(fields))).resolves.toEqual({
      saved: true,
    });
    expect(api.POST).toHaveBeenCalledWith(
      '/cms/contracts/{contractId}/device-networks',
      { params: { path: { contractId } }, body },
    );
    expect(refresh).toHaveBeenCalled();
  });

  it('edits one, keeping the password when the field is left empty', async () => {
    const api = apiAnswering(reply(200, { id: networkId }));

    await saveNetwork({}, formData({ ...fields, networkId, password: '' }));

    // No `password` key at all: sending one would replace it.
    expect(api.PATCH).toHaveBeenCalledWith(
      '/cms/contracts/{contractId}/device-networks/{networkId}',
      {
        params: { path: { contractId, networkId } },
        body: {
          name: 'Edificio',
          ssid: 'bluty building',
          netmask: '255.255.255.0',
          gateway: '192.168.1.1',
        },
      },
    );
  });

  it('replaces the password when one is typed on edit', async () => {
    const api = apiAnswering(reply(200, { id: networkId }));

    await saveNetwork({}, formData({ ...fields, networkId }));

    expect(api.PATCH).toHaveBeenCalledWith(
      '/cms/contracts/{contractId}/device-networks/{networkId}',
      { params: { path: { contractId, networkId } }, body },
    );
  });

  it('requires a password when adding', async () => {
    const api = apiAnswering(reply(201, {}));

    await expect(
      saveNetwork({}, formData({ ...fields, password: '' })),
    ).resolves.toEqual({ invalid: ['password'] });
    expect(api.POST).not.toHaveBeenCalled();
  });

  it('counts the SSID in bytes and refuses control characters, like the API and the devices', async () => {
    const api = apiAnswering(reply(201, {}));

    // 17 characters but 34 bytes; then a tab.
    for (const ssid of ['ñ'.repeat(17), 'a\tb']) {
      await expect(
        saveNetwork({}, formData({ ...fields, ssid })),
      ).resolves.toEqual({ invalid: ['ssid'] });
    }
    expect(api.POST).not.toHaveBeenCalled();

    await saveNetwork({}, formData({ ...fields, ssid: 'ñ'.repeat(16) }));
    expect(api.POST).toHaveBeenCalled();
  });

  it('validates like the API without calling it', async () => {
    const api = apiAnswering(reply(201, {}));

    const state = await saveNetwork(
      {},
      formData({
        ...fields,
        name: 'E',
        ssid: 'x'.repeat(33),
        // 7 characters, and a non-ASCII one.
        password: 'contraseña'.slice(0, 7),
        netmask: '255.255.255',
        gateway: '192.168.1.300',
      }),
    );

    expect(state.invalid).toEqual(
      expect.arrayContaining([
        'name',
        'ssid',
        'password',
        'netmask',
        'gateway',
      ]),
    );
    expect(api.POST).not.toHaveBeenCalled();
    await expect(
      saveNetwork({}, formData({ ...fields, password: 'contraseña' })),
    ).resolves.toEqual({ invalid: ['password'] });
    await expect(
      saveNetwork({}, formData({ ...fields, password: 'x'.repeat(64) })),
    ).resolves.toEqual({ invalid: ['password'] });
  });

  it.each([
    ['NETWORK_NAME_TAKEN', 409, { taken: true }],
    ['INVALID_NETMASK', 400, { invalid: ['netmask'] }],
    ['INVALID_GATEWAY', 400, { invalid: ['gateway'] }],
    ['DEVICE_IP_OUTSIDE_NETWORK', 409, { devicesOutside: true }],
    ['NETWORK_NOT_FOUND', 404, { error: 'not_found' }],
    ['VALIDATION_FAILED', 400, { error: 'unavailable' }],
  ])('maps %s', async (code, status, expected) => {
    apiAnswering(reply(status, { code }));

    await expect(
      saveNetwork({}, formData({ ...fields, networkId })),
    ).resolves.toEqual(expected);
  });

  it('ends the session on a 401', async () => {
    apiAnswering(reply(401));

    await expect(saveNetwork({}, formData(fields))).rejects.toThrow();
    expect(endSession).toHaveBeenCalledWith('es');
  });
});

describe('deleteNetwork', () => {
  const ids = { contractId, networkId };

  it('deletes a network', async () => {
    const api = apiAnswering(reply(204));

    await expect(deleteNetwork(ids, 'es')).resolves.toBeUndefined();
    expect(api.DELETE).toHaveBeenCalledWith(
      '/cms/contracts/{contractId}/device-networks/{networkId}',
      { params: { path: ids } },
    );
    expect(refresh).toHaveBeenCalled();
  });

  it('maps a network still in use and a missing one', async () => {
    apiAnswering(reply(409, { code: 'NETWORK_IN_USE' }));
    await expect(deleteNetwork(ids, 'es')).resolves.toBe('in_use');

    apiAnswering(reply(404, { code: 'NETWORK_NOT_FOUND' }));
    await expect(deleteNetwork(ids, 'es')).resolves.toBe('not_found');
  });
});

describe('getNetworkPassword', () => {
  const ids = { contractId, networkId };

  it('sends the user password and returns the Wi-Fi one, changing nothing', async () => {
    const api = apiAnswering(reply(201, { password: 'wifi-pass' }));

    await expect(getNetworkPassword(ids, 'my password', 'es')).resolves.toEqual(
      { data: { password: 'wifi-pass' } },
    );
    expect(api.POST).toHaveBeenCalledWith(
      '/cms/contracts/{contractId}/device-networks/{networkId}/password',
      { params: { path: ids }, body: { currentPassword: 'my password' } },
    );
    expect(refresh).not.toHaveBeenCalled();
  });

  it.each([
    [400, 'WRONG_CURRENT_PASSWORD', 'wrong_password'],
    [429, undefined, 'rate_limited'],
    [404, 'NETWORK_NOT_FOUND', 'not_found'],
    [500, undefined, 'unavailable'],
  ])('maps a %i %s', async (status, code, error) => {
    apiAnswering(reply(status, code ? { code } : undefined));

    await expect(getNetworkPassword(ids, 'pw', 'es')).resolves.toEqual({
      error,
    });
  });
});
