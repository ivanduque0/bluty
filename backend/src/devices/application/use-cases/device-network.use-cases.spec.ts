import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import {
  FakePasswordHasher,
  InMemoryCmsAccountRepository,
  TEST_PASSWORD,
} from '../../../cms-auth/application/testing/in-memory-cms-auth.js';
import { WrongCurrentPasswordError } from '../../../cms-users/domain/cms-user-errors.js';
import { seedContract } from '../../../contracts/application/testing/in-memory-contracts.js';
import { ContractNotFoundError } from '../../../contracts/domain/contract-errors.js';
import {
  DeviceIpOutsideNetworkError,
  InvalidGatewayError,
  InvalidNetmaskError,
  NetworkInUseError,
  NetworkNameTakenError,
  NetworkNotFoundError,
} from '../../domain/device-errors.js';
import type { DeviceNetwork } from '../../domain/device-network.js';
import {
  createDevicesTestKit,
  type DevicesTestKit,
} from '../testing/in-memory-devices.js';
import {
  CreateDeviceNetworkUseCase,
  DeleteDeviceNetworkUseCase,
  ListDeviceNetworksUseCase,
  UpdateDeviceNetworkUseCase,
  ViewDeviceNetworkPasswordUseCase,
  type DeviceNetworkInput,
} from './device-network.use-cases.js';

const actor: CmsPrincipal = { id: 'admin-1', role: 'super_admin' };

const building: DeviceNetworkInput = {
  name: 'Building',
  ssid: 'bluty-building',
  password: 'wifi-pass-123',
  netmask: '255.255.255.0',
  gateway: '192.168.1.1',
};

describe('device network use cases', () => {
  let kit: DevicesTestKit;
  let create: CreateDeviceNetworkUseCase;
  let update: UpdateDeviceNetworkUseCase;
  let remove: DeleteDeviceNetworkUseCase;

  beforeEach(async () => {
    kit = await createDevicesTestKit();
    create = new CreateDeviceNetworkUseCase(kit.unitOfWork, kit.cipher);
    update = new UpdateDeviceNetworkUseCase(kit.unitOfWork, kit.cipher);
    remove = new DeleteDeviceNetworkUseCase(kit.unitOfWork);
  });

  /** A controller anchored to the network, written straight to the repository. */
  async function anchorController(networkId: string, ipAddress: string) {
    return kit.controllers.create({
      id: crypto.randomUUID(),
      contractId: kit.contract.id,
      name: `Controller ${ipAddress}`,
      description: null,
      ipAddress,
      networkId,
      bleName: 'BLUTY-000000000000',
      connectivity: 'ble_only',
      thingName: null,
      secretEncrypted: 'encrypted(s)',
    });
  }

  describe('creating', () => {
    it('stores the password encrypted, returns the network without it, and audits without it', async () => {
      const network = await create.execute(actor, kit.contract.id, building);

      expect(network).toEqual({
        id: expect.any(String),
        contractId: kit.contract.id,
        name: 'Building',
        ssid: 'bluty-building',
        netmask: '255.255.255.0',
        gateway: '192.168.1.1',
        createdAt: expect.any(Date),
        updatedAt: expect.any(Date),
      });
      expect(kit.networks.rows.get(network.id)?.passwordEncrypted).toBe(
        'encrypted(wifi-pass-123)',
      );
      expect(kit.contractLock.locked).toEqual([kit.contract.id]);
      expect(kit.audit.entries).toEqual([
        {
          actorType: 'cms_user',
          actorId: actor.id,
          action: 'device_network.create',
          entityType: 'device_network',
          entityId: network.id,
          after: {
            id: network.id,
            contractId: kit.contract.id,
            name: 'Building',
            ssid: 'bluty-building',
            netmask: '255.255.255.0',
            gateway: '192.168.1.1',
          },
        },
      ]);
      expect(JSON.stringify(kit.audit.entries)).not.toContain('wifi-pass-123');
    });

    it('refuses a name already used in the contract, but not in another one', async () => {
      await create.execute(actor, kit.contract.id, building);

      await expect(
        create.execute(actor, kit.contract.id, { ...building, ssid: 'other' }),
      ).rejects.toThrow(NetworkNameTakenError);
      const other = await seedContract(kit.contracts);
      await expect(
        create.execute(actor, other.id, building),
      ).resolves.toMatchObject({ contractId: other.id });
    });

    it('refuses a netmask that is not contiguous, and a gateway that is not a host of its network', async () => {
      await expect(
        create.execute(actor, kit.contract.id, {
          ...building,
          netmask: '255.0.255.0',
        }),
      ).rejects.toThrow(InvalidNetmaskError);
      for (const gateway of ['192.168.1.0', '192.168.1.255']) {
        await expect(
          create.execute(actor, kit.contract.id, { ...building, gateway }),
        ).rejects.toThrow(InvalidGatewayError);
      }
      expect(kit.networks.rows.size).toBe(0);
      expect(kit.audit.entries).toHaveLength(0);
    });

    it('refuses an unknown contract', async () => {
      await expect(
        create.execute(actor, '00000000-0000-4000-8000-000000000000', building),
      ).rejects.toThrow(ContractNotFoundError);
    });
  });

  it("lists the contract's networks by name, without passwords", async () => {
    await create.execute(actor, kit.contract.id, building);
    await create.execute(actor, kit.contract.id, {
      ...building,
      name: 'Entrance',
      gateway: '10.0.0.1',
    });
    const other = await seedContract(kit.contracts);
    await create.execute(actor, other.id, { ...building, name: 'Annex' });

    const list = await new ListDeviceNetworksUseCase(
      kit.contracts,
      kit.networks,
    ).execute(kit.contract.id);

    expect(list.map((n) => n.name)).toEqual(['Building', 'Entrance']);
    expect(JSON.stringify(list)).not.toContain('wifi-pass-123');
  });

  describe('updating', () => {
    let network: DeviceNetwork;

    beforeEach(async () => {
      network = await create.execute(actor, kit.contract.id, building);
    });

    it('changes the fields sent, keeps the password when none is sent, and audits before and after', async () => {
      const after = await update.execute(actor, kit.contract.id, network.id, {
        name: 'Tower A',
        ssid: 'tower-a',
      });

      expect(after).toMatchObject({ name: 'Tower A', ssid: 'tower-a' });
      expect(kit.networks.rows.get(network.id)?.passwordEncrypted).toBe(
        'encrypted(wifi-pass-123)',
      );
      expect(kit.audit.entries.at(-1)).toEqual({
        actorType: 'cms_user',
        actorId: actor.id,
        action: 'device_network.update',
        entityType: 'device_network',
        entityId: network.id,
        before: expect.objectContaining({
          name: 'Building',
          ssid: 'bluty-building',
        }),
        after: expect.objectContaining({ name: 'Tower A', ssid: 'tower-a' }),
      });
      expect(kit.audit.entries.at(-1)?.after).not.toHaveProperty(
        'passwordChanged',
      );
    });

    it('replaces the password when sent, and audits only that it changed', async () => {
      await update.execute(actor, kit.contract.id, network.id, {
        password: 'new-wifi-pass',
      });

      expect(kit.networks.rows.get(network.id)?.passwordEncrypted).toBe(
        'encrypted(new-wifi-pass)',
      );
      expect(kit.audit.entries.at(-1)?.after).toMatchObject({
        passwordChanged: true,
      });
      const audited = JSON.stringify(kit.audit.entries);
      expect(audited).not.toContain('new-wifi-pass');
      expect(audited).not.toContain('wifi-pass-123');
    });

    it('refuses a name another network of the contract uses', async () => {
      await create.execute(actor, kit.contract.id, {
        ...building,
        name: 'Entrance',
      });

      await expect(
        update.execute(actor, kit.contract.id, network.id, {
          name: 'Entrance',
        }),
      ).rejects.toThrow(NetworkNameTakenError);
      // Its own name is not taken.
      await expect(
        update.execute(actor, kit.contract.id, network.id, {
          name: 'Building',
        }),
      ).resolves.toMatchObject({ name: 'Building' });
    });

    it('checks the netmask and gateway together, with the stored one when only one is sent', async () => {
      await expect(
        update.execute(actor, kit.contract.id, network.id, {
          netmask: '255.255.0.255',
        }),
      ).rejects.toThrow(InvalidNetmaskError);
      // The stored gateway, 192.168.1.1, is the broadcast address of 192.168.1.0/31.
      await expect(
        update.execute(actor, kit.contract.id, network.id, {
          netmask: '255.255.255.254',
        }),
      ).rejects.toThrow(InvalidGatewayError);
      await expect(
        update.execute(actor, kit.contract.id, network.id, {
          gateway: '192.168.1.255',
        }),
      ).rejects.toThrow(InvalidGatewayError);
    });

    it('refuses a netmask or gateway that would leave an anchored device outside, or on the gateway', async () => {
      await anchorController(network.id, '192.168.1.10');
      await kit.actuators.create({
        contractId: kit.contract.id,
        gateId: kit.gate.main.id,
        ipAddress: '192.168.1.200',
        networkId: network.id,
      });
      const audited = kit.audit.entries.length;

      // The actuator would be outside 192.168.1.0/25.
      await expect(
        update.execute(actor, kit.contract.id, network.id, {
          netmask: '255.255.255.128',
        }),
      ).rejects.toThrow(DeviceIpOutsideNetworkError);
      // The controller would be on the gateway's address.
      await expect(
        update.execute(actor, kit.contract.id, network.id, {
          gateway: '192.168.1.10',
        }),
      ).rejects.toThrow(DeviceIpOutsideNetworkError);
      // Both outside 10.0.0.0/24.
      await expect(
        update.execute(actor, kit.contract.id, network.id, {
          gateway: '10.0.0.1',
        }),
      ).rejects.toThrow(DeviceIpOutsideNetworkError);
      expect(kit.networks.rows.get(network.id)).toMatchObject({
        netmask: '255.255.255.0',
        gateway: '192.168.1.1',
      });
      expect(kit.audit.entries).toHaveLength(audited);

      // A change that keeps them inside is fine.
      await expect(
        update.execute(actor, kit.contract.id, network.id, {
          gateway: '192.168.1.254',
        }),
      ).resolves.toMatchObject({ gateway: '192.168.1.254' });
    });

    it("another contract's network: not found", async () => {
      const other = await seedContract(kit.contracts);

      await expect(
        update.execute(actor, other.id, network.id, { name: 'X1' }),
      ).rejects.toThrow(NetworkNotFoundError);
    });
  });

  describe('deleting', () => {
    let network: DeviceNetwork;

    beforeEach(async () => {
      network = await create.execute(actor, kit.contract.id, building);
    });

    it('deletes an empty network and audits a snapshot without the password', async () => {
      await remove.execute(actor, kit.contract.id, network.id);

      expect(kit.networks.rows.size).toBe(0);
      expect(kit.audit.entries.at(-1)).toMatchObject({
        action: 'device_network.delete',
        entityType: 'device_network',
        entityId: network.id,
        before: expect.objectContaining({ name: 'Building' }),
      });
      expect(JSON.stringify(kit.audit.entries)).not.toContain('wifi-pass-123');
    });

    it('refuses while a controller or an actuator is anchored to it', async () => {
      const controller = await anchorController(network.id, '192.168.1.10');
      await expect(
        remove.execute(actor, kit.contract.id, network.id),
      ).rejects.toThrow(NetworkInUseError);

      await kit.controllers.delete(controller.id);
      await kit.actuators.create({
        contractId: kit.contract.id,
        gateId: kit.gate.main.id,
        ipAddress: '192.168.1.20',
        networkId: network.id,
      });
      await expect(
        remove.execute(actor, kit.contract.id, network.id),
      ).rejects.toThrow(NetworkInUseError);
      expect(kit.networks.rows.size).toBe(1);
    });

    it("another contract's network: not found", async () => {
      const other = await seedContract(kit.contracts);

      await expect(remove.execute(actor, other.id, network.id)).rejects.toThrow(
        NetworkNotFoundError,
      );
      expect(kit.networks.rows.size).toBe(1);
    });
  });

  describe('viewing the password', () => {
    let accounts: InMemoryCmsAccountRepository;
    let admin: CmsPrincipal;
    let view: ViewDeviceNetworkPasswordUseCase;
    let network: DeviceNetwork;

    beforeEach(async () => {
      accounts = new InMemoryCmsAccountRepository();
      const account = accounts.seed('super_admin');
      admin = { id: account.id, role: account.role };
      view = new ViewDeviceNetworkPasswordUseCase(
        kit.unitOfWork,
        kit.cipher,
        accounts,
        new FakePasswordHasher(),
      );
      network = await create.execute(actor, kit.contract.id, building);
    });

    it('with the right password: the Wi-Fi password, audited without it', async () => {
      const password = await view.execute(
        admin,
        kit.contract.id,
        network.id,
        TEST_PASSWORD,
      );

      expect(password).toBe('wifi-pass-123');
      expect(kit.audit.entries.at(-1)).toEqual({
        actorType: 'cms_user',
        actorId: admin.id,
        action: 'device_network.view_password',
        entityType: 'device_network',
        entityId: network.id,
      });
      expect(JSON.stringify(kit.audit.entries)).not.toContain('wifi-pass-123');
    });

    it('with a wrong password: WrongCurrentPasswordError before any lookup, nothing audited', async () => {
      const audited = kit.audit.entries.length;

      await expect(
        view.execute(admin, kit.contract.id, network.id, 'not it'),
      ).rejects.toThrow(WrongCurrentPasswordError);
      // Even for a network that doesn't exist: the password comes first.
      await expect(
        view.execute(
          admin,
          kit.contract.id,
          '00000000-0000-4000-8000-000000000000',
          'not it',
        ),
      ).rejects.toThrow(WrongCurrentPasswordError);
      accounts.markDeleted(admin.id);
      await expect(
        view.execute(admin, kit.contract.id, network.id, TEST_PASSWORD),
      ).rejects.toThrow(WrongCurrentPasswordError);
      expect(kit.audit.entries).toHaveLength(audited);
    });

    it("another contract's network or an unknown contract: not found, nothing audited", async () => {
      const other = await seedContract(kit.contracts);
      const audited = kit.audit.entries.length;

      await expect(
        view.execute(admin, other.id, network.id, TEST_PASSWORD),
      ).rejects.toThrow(NetworkNotFoundError);
      await expect(
        view.execute(
          admin,
          '00000000-0000-4000-8000-000000000000',
          network.id,
          TEST_PASSWORD,
        ),
      ).rejects.toThrow(ContractNotFoundError);
      expect(kit.audit.entries).toHaveLength(audited);
    });
  });
});
