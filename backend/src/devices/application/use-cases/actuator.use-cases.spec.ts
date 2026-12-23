import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import {
  FakePasswordHasher,
  InMemoryCmsAccountRepository,
  TEST_PASSWORD,
} from '../../../cms-auth/application/testing/in-memory-cms-auth.js';
import { WrongCurrentPasswordError } from '../../../cms-users/domain/cms-user-errors.js';
import { seedContract } from '../../../contracts/application/testing/in-memory-contracts.js';
import { ContractNotFoundError } from '../../../contracts/domain/contract-errors.js';
import { GateNotFoundError } from '../../../gates/domain/gate-errors.js';
import {
  ActuatorNotFoundError,
  DeviceLinkedInNetworkError,
  DeviceWithoutNetworkError,
  GateAlreadyHasActuatorError,
  IpAddressTakenError,
  IpOutsideNetworkError,
  NetworkNotFoundError,
} from '../../domain/device-errors.js';
import type { DeviceNetwork } from '../../domain/device-network.js';
import {
  createDevicesTestKit,
  seedNetwork,
  type DevicesTestKit,
} from '../testing/in-memory-devices.js';
import {
  CreateActuatorUseCase,
  DeleteActuatorUseCase,
  GetActuatorProvisioningUseCase,
  ListActuatorsUseCase,
  UpdateActuatorUseCase,
} from './actuator.use-cases.js';
import { CreateControllerUseCase } from './controller-device.use-cases.js';

const actor: CmsPrincipal = { id: 'staff-1', role: 'staff' };

describe('actuator use cases', () => {
  let kit: DevicesTestKit;
  let create: CreateActuatorUseCase;

  beforeEach(async () => {
    kit = await createDevicesTestKit();
    create = new CreateActuatorUseCase(kit.unitOfWork);
  });

  it('installs an actuator on a gate, locking contract and gate, and audits it', async () => {
    const actuator = await create.execute(actor, kit.contract.id, {
      gateId: kit.gate.main.id,
      ipAddress: '192.168.1.20',
    });

    expect(actuator).toMatchObject({
      contractId: kit.contract.id,
      gateId: kit.gate.main.id,
      ipAddress: '192.168.1.20',
    });
    expect(kit.contractLock.locked).toEqual([kit.contract.id]);
    expect(kit.gates.locked).toEqual([kit.gate.main.id]);
    expect(kit.audit.entries).toEqual([
      expect.objectContaining({
        action: 'actuator.create',
        entityId: actuator.id,
      }),
    ]);
  });

  it('allows one actuator per gate', async () => {
    await create.execute(actor, kit.contract.id, {
      gateId: kit.gate.main.id,
      ipAddress: '192.168.1.20',
    });

    await expect(
      create.execute(actor, kit.contract.id, {
        gateId: kit.gate.main.id,
        ipAddress: '192.168.1.21',
      }),
    ).rejects.toBeInstanceOf(GateAlreadyHasActuatorError);
  });

  it('rejects deleted gates and gates of another contract', async () => {
    const other = await kit.contracts.create({
      ...kit.contract,
      name: 'Other',
    });
    const foreign = await kit.gates.create({
      contractId: other.id,
      name: 'Foreign',
      type: 'vehicle',
    });
    await kit.gates.softDelete(kit.gate.side.id, kit.clock.now());

    for (const gateId of [foreign.id, kit.gate.side.id]) {
      await expect(
        create.execute(actor, kit.contract.id, {
          gateId,
          ipAddress: '192.168.1.20',
        }),
      ).rejects.toBeInstanceOf(GateNotFoundError);
    }
  });

  it('rejects an IP used by a controller or another actuator', async () => {
    await new CreateControllerUseCase(kit.unitOfWork, kit.cipher).execute(
      actor,
      kit.contract.id,
      {
        name: 'Lobby',
        description: null,
        ipAddress: '192.168.1.10',
        connectivity: 'online',
      },
    );
    await create.execute(actor, kit.contract.id, {
      gateId: kit.gate.main.id,
      ipAddress: '192.168.1.20',
    });

    for (const ipAddress of ['192.168.1.10', '192.168.1.20']) {
      await expect(
        create.execute(actor, kit.contract.id, {
          gateId: kit.gate.side.id,
          ipAddress,
        }),
      ).rejects.toBeInstanceOf(IpAddressTakenError);
    }
    expect(kit.gates.withActuator.has(kit.gate.side.id)).toBe(false);
  });

  it('changes the IP, keeping its own, and audits before and after', async () => {
    const actuator = await create.execute(actor, kit.contract.id, {
      gateId: kit.gate.main.id,
      ipAddress: '192.168.1.20',
    });
    const update = new UpdateActuatorUseCase(kit.unitOfWork);

    await update.execute(actor, kit.contract.id, actuator.id, {
      ipAddress: '192.168.1.20',
    });
    const moved = await update.execute(actor, kit.contract.id, actuator.id, {
      ipAddress: '192.168.1.30',
    });

    expect(moved.ipAddress).toBe('192.168.1.30');
    expect(kit.audit.entries.at(-1)).toMatchObject({
      action: 'actuator.update',
      before: expect.objectContaining({ ipAddress: '192.168.1.20' }),
      after: expect.objectContaining({ ipAddress: '192.168.1.30' }),
    });
  });

  it('deletes an actuator with its links, freeing the gate', async () => {
    const actuator = await create.execute(actor, kit.contract.id, {
      gateId: kit.gate.main.id,
      ipAddress: '192.168.1.20',
    });
    await kit.links.create({
      controllerId: 'controller-1',
      actuatorId: actuator.id,
      localKeyEncrypted: 'encrypted(k)',
    });

    await new DeleteActuatorUseCase(kit.unitOfWork).execute(
      actor,
      kit.contract.id,
      actuator.id,
    );

    expect(kit.links.rows.size).toBe(0);
    expect(kit.gates.withActuator.size).toBe(0);
    expect(
      await new ListActuatorsUseCase(kit.contracts, kit.actuators).execute(
        kit.contract.id,
      ),
    ).toEqual([]);
    await expect(
      new DeleteActuatorUseCase(kit.unitOfWork).execute(
        actor,
        kit.contract.id,
        actuator.id,
      ),
    ).rejects.toBeInstanceOf(ActuatorNotFoundError);
  });

  describe('anchored to a network (ADR-0014)', () => {
    let building: DeviceNetwork;
    let update: UpdateActuatorUseCase;

    beforeEach(async () => {
      building = await seedNetwork(kit);
      update = new UpdateActuatorUseCase(kit.unitOfWork);
    });

    it('without a network, as before: networkId null', async () => {
      const actuator = await create.execute(actor, kit.contract.id, {
        gateId: kit.gate.main.id,
        ipAddress: '192.168.1.20',
      });

      expect(actuator.networkId).toBeNull();
      expect(kit.audit.entries.at(-1)?.after).toMatchObject({
        networkId: null,
      });
    });

    it('installs an actuator on a network of the contract, audited with it', async () => {
      const actuator = await create.execute(actor, kit.contract.id, {
        gateId: kit.gate.main.id,
        ipAddress: '192.168.1.20',
        networkId: building.id,
      });

      expect(kit.actuators.rows.get(actuator.id)?.networkId).toBe(building.id);
      expect(kit.audit.entries.at(-1)?.after).toMatchObject({
        networkId: building.id,
      });
    });

    it("refuses another contract's network, and an IP that isn't a host of its network", async () => {
      const other = await seedContract(kit.contracts);
      const foreign = await seedNetwork(kit, { contractId: other.id });

      await expect(
        create.execute(actor, kit.contract.id, {
          gateId: kit.gate.main.id,
          ipAddress: '192.168.1.20',
          networkId: foreign.id,
        }),
      ).rejects.toThrow(NetworkNotFoundError);
      for (const ipAddress of [
        '10.0.0.20',
        '192.168.1.0',
        '192.168.1.255',
        '192.168.1.1',
      ]) {
        await expect(
          create.execute(actor, kit.contract.id, {
            gateId: kit.gate.main.id,
            ipAddress,
            networkId: building.id,
          }),
        ).rejects.toThrow(IpOutsideNetworkError);
      }
      expect(kit.actuators.rows.size).toBe(0);
      expect(kit.gates.withActuator.size).toBe(0);
    });

    it('checks a new IP or a new network, and moves an unlinked actuator', async () => {
      const entrance = await seedNetwork(kit, {
        name: 'Entrance',
        gateway: '10.0.0.1',
      });
      const actuator = await create.execute(actor, kit.contract.id, {
        gateId: kit.gate.main.id,
        ipAddress: '192.168.1.20',
        networkId: building.id,
      });

      await expect(
        update.execute(actor, kit.contract.id, actuator.id, {
          ipAddress: '10.0.0.20',
        }),
      ).rejects.toThrow(IpOutsideNetworkError);
      await expect(
        update.execute(actor, kit.contract.id, actuator.id, {
          networkId: entrance.id,
        }),
      ).rejects.toThrow(IpOutsideNetworkError);
      const moved = await update.execute(actor, kit.contract.id, actuator.id, {
        ipAddress: '10.0.0.20',
        networkId: entrance.id,
      });
      expect(moved).toMatchObject({
        ipAddress: '10.0.0.20',
        networkId: entrance.id,
      });
      expect(kit.audit.entries.at(-1)).toMatchObject({
        action: 'actuator.update',
        before: expect.objectContaining({ networkId: building.id }),
        after: expect.objectContaining({ networkId: entrance.id }),
      });
    });

    it('refuses to move a linked actuator to another network or to none', async () => {
      const entrance = await seedNetwork(kit, { name: 'Entrance' });
      const actuator = await create.execute(actor, kit.contract.id, {
        gateId: kit.gate.main.id,
        ipAddress: '192.168.1.20',
        networkId: building.id,
      });
      await kit.links.create({
        controllerId: 'controller-1',
        actuatorId: actuator.id,
        localKeyEncrypted: 'encrypted(k)',
      });

      for (const networkId of [entrance.id, null]) {
        await expect(
          update.execute(actor, kit.contract.id, actuator.id, { networkId }),
        ).rejects.toThrow(DeviceLinkedInNetworkError);
      }
      expect(kit.actuators.rows.get(actuator.id)?.networkId).toBe(building.id);
    });
  });

  describe('provisioning data', () => {
    let accounts: InMemoryCmsAccountRepository;
    let admin: CmsPrincipal;
    let provisioning: GetActuatorProvisioningUseCase;
    let building: DeviceNetwork;

    beforeEach(async () => {
      accounts = new InMemoryCmsAccountRepository();
      const account = accounts.seed('super_admin');
      admin = { id: account.id, role: account.role };
      provisioning = new GetActuatorProvisioningUseCase(
        kit.unitOfWork,
        kit.cipher,
        accounts,
        new FakePasswordHasher(),
      );
      building = await seedNetwork(kit);
    });

    async function linkController(
      actuatorId: string,
      ipAddress: string,
      localKey: string,
    ) {
      const controller = await kit.controllers.create({
        id: crypto.randomUUID(),
        contractId: kit.contract.id,
        name: `Controller ${ipAddress}`,
        description: null,
        ipAddress,
        networkId: building.id,
        bleName: 'BLUTY-000000000000',
        connectivity: 'ble_only',
        thingName: null,
        secretEncrypted: 'encrypted(controller-secret)',
      });
      await kit.links.create({
        controllerId: controller.id,
        actuatorId,
        localKeyEncrypted: kit.cipher.encrypt(localKey),
      });
      return controller;
    }

    it('with the right password: its IP, network and linked controllers with their keys, sorted; audited without secrets', async () => {
      const actuator = await create.execute(actor, kit.contract.id, {
        gateId: kit.gate.main.id,
        ipAddress: '192.168.1.20',
        networkId: building.id,
      });
      const first = await linkController(actuator.id, '192.168.1.10', 'key-1');
      const second = await linkController(actuator.id, '192.168.1.11', 'key-2');

      const data = await provisioning.execute(
        admin,
        kit.contract.id,
        actuator.id,
        TEST_PASSWORD,
      );

      expect(data).toEqual({
        actuatorId: actuator.id,
        ipAddress: '192.168.1.20',
        network: {
          ssid: 'bluty-building',
          password: 'wifi-pass-123',
          netmask: '255.255.255.0',
          gateway: '192.168.1.1',
        },
        controllers: [
          {
            controllerId: first.id,
            ipAddress: '192.168.1.10',
            localKey: 'key-1',
          },
          {
            controllerId: second.id,
            ipAddress: '192.168.1.11',
            localKey: 'key-2',
          },
        ].sort((a, b) => a.controllerId.localeCompare(b.controllerId)),
      });
      expect(kit.audit.entries.at(-1)).toEqual({
        actorType: 'cms_user',
        actorId: admin.id,
        action: 'actuator.view_provisioning',
        entityType: 'actuator',
        entityId: actuator.id,
      });
      const audited = JSON.stringify(kit.audit.entries);
      for (const value of ['wifi-pass-123', 'key-1', 'key-2']) {
        expect(audited).not.toContain(value);
      }
    });

    it('a wrong password: WrongCurrentPasswordError before any lookup, nothing audited', async () => {
      const actuator = await create.execute(actor, kit.contract.id, {
        gateId: kit.gate.main.id,
        ipAddress: '192.168.1.20',
        networkId: building.id,
      });
      const audited = kit.audit.entries.length;

      await expect(
        provisioning.execute(admin, kit.contract.id, actuator.id, 'not it'),
      ).rejects.toThrow(WrongCurrentPasswordError);
      await expect(
        provisioning.execute(
          admin,
          kit.contract.id,
          '00000000-0000-4000-8000-000000000000',
          'not it',
        ),
      ).rejects.toThrow(WrongCurrentPasswordError);
      accounts.markDeleted(admin.id);
      await expect(
        provisioning.execute(
          admin,
          kit.contract.id,
          actuator.id,
          TEST_PASSWORD,
        ),
      ).rejects.toThrow(WrongCurrentPasswordError);
      expect(kit.audit.entries).toHaveLength(audited);
    });

    it('an actuator without a network: DeviceWithoutNetworkError, nothing audited', async () => {
      const actuator = await create.execute(actor, kit.contract.id, {
        gateId: kit.gate.main.id,
        ipAddress: '192.168.1.20',
      });
      const audited = kit.audit.entries.length;

      await expect(
        provisioning.execute(
          admin,
          kit.contract.id,
          actuator.id,
          TEST_PASSWORD,
        ),
      ).rejects.toThrow(DeviceWithoutNetworkError);
      expect(kit.audit.entries).toHaveLength(audited);
    });

    it("another contract's actuator or an unknown contract: not found, nothing audited", async () => {
      const actuator = await create.execute(actor, kit.contract.id, {
        gateId: kit.gate.main.id,
        ipAddress: '192.168.1.20',
        networkId: building.id,
      });
      const other = await seedContract(kit.contracts);
      const audited = kit.audit.entries.length;

      await expect(
        provisioning.execute(admin, other.id, actuator.id, TEST_PASSWORD),
      ).rejects.toThrow(ActuatorNotFoundError);
      await expect(
        provisioning.execute(
          admin,
          '00000000-0000-4000-8000-000000000000',
          actuator.id,
          TEST_PASSWORD,
        ),
      ).rejects.toThrow(ContractNotFoundError);
      expect(kit.audit.entries).toHaveLength(audited);
    });
  });
});
