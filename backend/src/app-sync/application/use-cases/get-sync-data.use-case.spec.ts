import { DeviceMismatchError } from '../../../app-auth/domain/app-auth-errors.js';
import type { SyncContract, SyncMembership } from '../ports/sync-read-model.js';
import { createSyncTestKit } from '../testing/in-memory-sync.js';

const LIMITS = {
  maxPrimaryPerUnit: 2,
  maxSecondaryPerUnit: 4,
  maxEmployeePerUnit: 3,
};
const TORRES: SyncContract = {
  id: 'torres',
  name: 'Torres del Parque',
  timezone: 'America/Caracas',
  ...LIMITS,
};
const QUINTA: SyncContract = {
  id: 'quinta',
  name: 'Quinta Real',
  timezone: 'America/Caracas',
  ...LIMITS,
};

const membership = (
  id: string,
  contract: SyncContract,
  overrides: Partial<SyncMembership> = {},
): SyncMembership => ({
  id,
  role: 'employee',
  suspended: false,
  scheduleMode: 'scheduled',
  scheduleRules: [{ dayOfWeek: 'monday', startMinute: 480, endMinute: 1020 }],
  unit: { id: `${id}-unit`, label: 'Apt 4B' },
  contract,
  ...overrides,
});

describe('GetSyncDataUseCase', () => {
  let kit: ReturnType<typeof createSyncTestKit>;
  let deviceId: string;

  beforeEach(async () => {
    kit = createSyncTestKit();
    deviceId = (
      await kit.devices.bind({
        userId: 'user-1',
        deviceIdentifier: 'android-id',
        deviceName: null,
        platform: 'android',
      })
    ).id;
    kit.readModel.gates = [
      { id: 'main', contractId: 'torres', name: 'Main gate', type: 'vehicle' },
      {
        id: 'side',
        contractId: 'torres',
        name: 'Side door',
        type: 'pedestrian',
      },
      { id: 'q-main', contractId: 'quinta', name: 'Entrance', type: 'vehicle' },
    ];
    kit.readModel.controllers = [
      {
        id: 'lobby',
        contractId: 'torres',
        name: 'Lobby principal',
        bleName: 'BLUTY-AAA',
        secretEncrypted: 'encrypted(torres-secret)',
        gateIds: ['main', 'side'],
      },
      {
        id: 'q-lobby',
        contractId: 'quinta',
        name: 'Entrada',
        bleName: 'BLUTY-BBB',
        secretEncrypted: 'encrypted(quinta-secret)',
        gateIds: ['q-main'],
      },
    ];
  });

  const sync = () =>
    kit.sync.execute({ userId: 'user-1', deviceId }, 'android-id');

  it('sends each membership with its schedule and restrictions already combined', async () => {
    kit.readModel.memberships = [membership('m1', TORRES)];
    kit.restrictions.byMembership.set('m1', {
      gateIds: {
        contract: new Set(),
        unit: new Set(['side']),
        membership: new Set(),
      },
      services: {
        contract: new Set(['remote_open']),
        unit: new Set(),
        membership: new Set(),
      },
    });

    const data = await sync();

    expect(data.validityDays).toBe(7);
    expect(data.memberships[0]).toMatchObject({
      id: 'm1',
      scheduleMode: 'scheduled',
      scheduleRules: [
        { dayOfWeek: 'monday', startMinute: 480, endMinute: 1020 },
      ],
      access: {
        gates: [
          {
            gateId: 'main',
            type: 'vehicle',
            allowed: true,
            restrictedAt: null,
          },
          {
            gateId: 'side',
            type: 'pedestrian',
            allowed: false,
            restrictedAt: 'unit',
          },
        ],
        services: [
          { service: 'remote_open', allowed: false, restrictedAt: 'contract' },
          { service: 'ble_open', allowed: true, restrictedAt: null },
        ],
      },
    });
  });

  it('only sends controller secrets for buildings where the user is not suspended', async () => {
    kit.readModel.memberships = [
      membership('m1', TORRES, { suspended: true }),
      membership('m2', TORRES),
      membership('m3', QUINTA, { suspended: true }),
    ];

    const data = await sync();

    expect(data.memberships.map((m) => [m.id, m.suspended])).toEqual([
      ['m1', true],
      ['m2', false],
      ['m3', true],
    ]);
    expect(data.controllers).toEqual([
      {
        id: 'lobby',
        contractId: 'torres',
        name: 'Lobby principal',
        bleName: 'BLUTY-AAA',
        secret: 'torres-secret',
        gateIds: ['main', 'side'],
      },
    ]);
  });

  it('records the sync on the device', async () => {
    kit.readModel.memberships = [membership('m1', TORRES)];

    const data = await sync();

    expect(data.syncedAt).toEqual(kit.clock.now());
    expect(kit.devices.rows.get(deviceId)?.lastSyncAt).toEqual(kit.clock.now());
  });

  it('rejects a different device identifier without sending anything or recording the sync', async () => {
    kit.readModel.memberships = [membership('m1', TORRES)];

    await expect(
      kit.sync.execute({ userId: 'user-1', deviceId }, 'another-phone'),
    ).rejects.toBeInstanceOf(DeviceMismatchError);
    expect(kit.devices.rows.get(deviceId)?.lastSyncAt).toBeNull();
  });
});
