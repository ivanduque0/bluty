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
  ControllerNameTakenError,
  ControllerNotFoundError,
  IpAddressTakenError,
} from '../../domain/device-errors.js';
import {
  createDevicesTestKit,
  type DevicesTestKit,
} from '../testing/in-memory-devices.js';
import {
  CreateControllerUseCase,
  DeleteControllerUseCase,
  GetControllerProvisioningUseCase,
  ListControllersUseCase,
  RotateControllerSecretUseCase,
  UpdateControllerUseCase,
  type ControllerInput,
} from './controller-device.use-cases.js';

const actor: CmsPrincipal = { id: 'staff-1', role: 'staff' };

const lobby: ControllerInput = {
  name: 'Lobby',
  description: null,
  ipAddress: '192.168.1.10',
  connectivity: 'online',
};

describe('controller use cases', () => {
  let kit: DevicesTestKit;
  let create: CreateControllerUseCase;
  let update: UpdateControllerUseCase;

  beforeEach(async () => {
    kit = await createDevicesTestKit();
    create = new CreateControllerUseCase(kit.unitOfWork, kit.cipher);
    update = new UpdateControllerUseCase(kit.unitOfWork);
  });

  describe('creating', () => {
    it('generates the BLE name, thing name and secret, stores the secret encrypted and audits without it', async () => {
      const { controller, secret } = await create.execute(
        actor,
        kit.contract.id,
        lobby,
      );

      expect(controller).toMatchObject({
        name: 'Lobby',
        ipAddress: '192.168.1.10',
        bleName: expect.stringMatching(/^BLUTY-[0-9A-F]{12}$/),
        thingName: `bluty-${controller.id}`,
        status: 'offline',
      });
      expect(secret).toMatch(/^[A-Za-z0-9_-]{43}$/);
      expect(kit.controllers.rows.get(controller.id)?.secretEncrypted).toBe(
        `encrypted(${secret})`,
      );
      expect(kit.contractLock.locked).toEqual([kit.contract.id]);

      const [entry] = kit.audit.entries;
      expect(entry).toMatchObject({
        action: 'controller.create',
        entityId: controller.id,
      });
      expect(JSON.stringify(entry)).not.toContain(secret);
    });

    it('gives BLE-only controllers no thing name', async () => {
      const { controller } = await create.execute(actor, kit.contract.id, {
        ...lobby,
        connectivity: 'ble_only',
      });

      expect(controller.thingName).toBeNull();
    });

    it('rejects a repeated name, and an IP used by a controller or an actuator', async () => {
      await create.execute(actor, kit.contract.id, lobby);
      await kit.actuators.create({
        contractId: kit.contract.id,
        gateId: kit.gate.main.id,
        ipAddress: '192.168.1.20',
      });

      await expect(
        create.execute(actor, kit.contract.id, {
          ...lobby,
          ipAddress: '192.168.1.11',
        }),
      ).rejects.toBeInstanceOf(ControllerNameTakenError);
      await expect(
        create.execute(actor, kit.contract.id, { ...lobby, name: 'Garage' }),
      ).rejects.toBeInstanceOf(IpAddressTakenError);
      await expect(
        create.execute(actor, kit.contract.id, {
          ...lobby,
          name: 'Garage',
          ipAddress: '192.168.1.20',
        }),
      ).rejects.toBeInstanceOf(IpAddressTakenError);
    });

    it('allows the same name and IP in another contract', async () => {
      const other = await kit.contracts.create({
        ...kit.contract,
        name: 'Other',
      });
      await create.execute(actor, kit.contract.id, lobby);

      await expect(
        create.execute(actor, other.id, lobby),
      ).resolves.toBeDefined();
    });

    it('requires an active contract', async () => {
      await kit.contracts.softDelete(kit.contract.id, kit.clock.now());

      await expect(
        create.execute(actor, kit.contract.id, lobby),
      ).rejects.toBeInstanceOf(ContractNotFoundError);
      await expect(
        new ListControllersUseCase(kit.contracts, kit.controllers).execute(
          kit.contract.id,
        ),
      ).rejects.toBeInstanceOf(ContractNotFoundError);
    });
  });

  describe('updating', () => {
    it('changes fields, keeping its own name and IP, and audits before and after', async () => {
      const { controller } = await create.execute(
        actor,
        kit.contract.id,
        lobby,
      );

      const updated = await update.execute(
        actor,
        kit.contract.id,
        controller.id,
        {
          name: 'Lobby',
          ipAddress: '192.168.1.10',
          description: 'Behind the desk',
        },
      );

      expect(updated.description).toBe('Behind the desk');
      expect(kit.audit.entries.at(-1)).toMatchObject({
        action: 'controller.update',
        before: expect.objectContaining({ description: null }),
        after: expect.objectContaining({ description: 'Behind the desk' }),
      });
    });

    it('assigns or removes the thing name when connectivity changes', async () => {
      const { controller } = await create.execute(
        actor,
        kit.contract.id,
        lobby,
      );

      const bleOnly = await update.execute(
        actor,
        kit.contract.id,
        controller.id,
        { connectivity: 'ble_only' },
      );
      const online = await update.execute(
        actor,
        kit.contract.id,
        controller.id,
        { connectivity: 'online' },
      );

      expect(bleOnly.thingName).toBeNull();
      expect(online.thingName).toBe(`bluty-${controller.id}`);
    });

    it('rejects a name or IP taken by another device', async () => {
      await create.execute(actor, kit.contract.id, lobby);
      const { controller: garage } = await create.execute(
        actor,
        kit.contract.id,
        { ...lobby, name: 'Garage', ipAddress: '192.168.1.11' },
      );

      await expect(
        update.execute(actor, kit.contract.id, garage.id, { name: 'Lobby' }),
      ).rejects.toBeInstanceOf(ControllerNameTakenError);
      await expect(
        update.execute(actor, kit.contract.id, garage.id, {
          ipAddress: '192.168.1.10',
        }),
      ).rejects.toBeInstanceOf(IpAddressTakenError);
    });

    it('does not find a controller through another contract', async () => {
      const { controller } = await create.execute(
        actor,
        kit.contract.id,
        lobby,
      );
      const other = await kit.contracts.create({
        ...kit.contract,
        name: 'Other',
      });

      await expect(
        update.execute(actor, other.id, controller.id, { name: 'X1' }),
      ).rejects.toBeInstanceOf(ControllerNotFoundError);
    });
  });

  it('rotates the secret and audits it without the secret', async () => {
    const { controller, secret } = await create.execute(
      actor,
      kit.contract.id,
      lobby,
    );

    const rotated = await new RotateControllerSecretUseCase(
      kit.unitOfWork,
      kit.cipher,
    ).execute(actor, kit.contract.id, controller.id);

    expect(rotated).not.toBe(secret);
    expect(kit.controllers.rows.get(controller.id)?.secretEncrypted).toBe(
      `encrypted(${rotated})`,
    );
    const entry = kit.audit.entries.at(-1);
    expect(entry).toMatchObject({ action: 'controller.rotate_secret' });
    expect(JSON.stringify(entry)).not.toContain(rotated);
  });

  describe('provisioning data', () => {
    let accounts: InMemoryCmsAccountRepository;
    let admin: CmsPrincipal;
    let provisioning: GetControllerProvisioningUseCase;

    beforeEach(() => {
      accounts = new InMemoryCmsAccountRepository();
      const account = accounts.seed('super_admin');
      admin = { id: account.id, role: account.role };
      provisioning = new GetControllerProvisioningUseCase(
        kit.unitOfWork,
        kit.cipher,
        accounts,
        new FakePasswordHasher(),
      );
    });

    async function linkGate(controllerId: string, gateId: string, ip: string) {
      const actuator = await kit.actuators.create({
        contractId: kit.contract.id,
        gateId,
        ipAddress: ip,
      });
      await kit.links.create({
        controllerId,
        actuatorId: actuator.id,
        localKeyEncrypted: 'encrypted(k)',
      });
    }

    it('with the right password: the current secret (not rotated) and the gates of its linked actuators, audited without the secret', async () => {
      const { controller, secret } = await create.execute(
        actor,
        kit.contract.id,
        lobby,
      );
      await linkGate(controller.id, kit.gate.side.id, '192.168.1.21');
      await linkGate(controller.id, kit.gate.main.id, '192.168.1.20');

      const data = await provisioning.execute(
        admin,
        kit.contract.id,
        controller.id,
        TEST_PASSWORD,
      );

      expect(data).toEqual({
        controllerId: controller.id,
        secret,
        gateIds: [kit.gate.main.id, kit.gate.side.id].sort(),
      });
      expect(kit.controllers.rows.get(controller.id)?.secretEncrypted).toBe(
        `encrypted(${secret})`,
      );
      const entry = kit.audit.entries.at(-1);
      expect(entry).toMatchObject({
        actorType: 'cms_user',
        actorId: admin.id,
        action: 'controller.view_provisioning',
        entityType: 'controller',
        entityId: controller.id,
      });
      expect(JSON.stringify(entry)).not.toContain(secret);
    });

    it('a controller with no linked actuators has no gates', async () => {
      const { controller } = await create.execute(
        actor,
        kit.contract.id,
        lobby,
      );

      const data = await provisioning.execute(
        admin,
        kit.contract.id,
        controller.id,
        TEST_PASSWORD,
      );

      expect(data.gateIds).toEqual([]);
    });

    it('with a wrong password: WrongCurrentPasswordError, nothing audited', async () => {
      const { controller } = await create.execute(
        actor,
        kit.contract.id,
        lobby,
      );
      const audited = kit.audit.entries.length;

      await expect(
        provisioning.execute(admin, kit.contract.id, controller.id, 'not it'),
      ).rejects.toThrow(WrongCurrentPasswordError);
      expect(kit.audit.entries).toHaveLength(audited);
    });

    it('an account deleted since its token was issued is refused like a wrong password', async () => {
      const { controller } = await create.execute(
        actor,
        kit.contract.id,
        lobby,
      );
      accounts.markDeleted(admin.id);

      await expect(
        provisioning.execute(
          admin,
          kit.contract.id,
          controller.id,
          TEST_PASSWORD,
        ),
      ).rejects.toThrow(WrongCurrentPasswordError);
    });

    it("another contract's controller or an unknown contract: not found, nothing audited", async () => {
      const { controller } = await create.execute(
        actor,
        kit.contract.id,
        lobby,
      );
      const other = await seedContract(kit.contracts);
      const audited = kit.audit.entries.length;

      await expect(
        provisioning.execute(admin, other.id, controller.id, TEST_PASSWORD),
      ).rejects.toThrow(ControllerNotFoundError);
      await expect(
        provisioning.execute(
          admin,
          '00000000-0000-4000-8000-000000000000',
          controller.id,
          TEST_PASSWORD,
        ),
      ).rejects.toThrow(ContractNotFoundError);
      expect(kit.audit.entries).toHaveLength(audited);
    });
  });

  it('deletes a controller with its links, and audits a snapshot', async () => {
    const { controller } = await create.execute(actor, kit.contract.id, lobby);
    await kit.links.create({
      controllerId: controller.id,
      actuatorId: 'actuator-1',
      localKeyEncrypted: 'encrypted(k)',
    });

    await new DeleteControllerUseCase(kit.unitOfWork).execute(
      actor,
      kit.contract.id,
      controller.id,
    );

    expect(kit.controllers.rows.size).toBe(0);
    expect(kit.links.rows.size).toBe(0);
    expect(kit.audit.entries.at(-1)).toMatchObject({
      action: 'controller.delete',
      before: expect.objectContaining({ name: 'Lobby' }),
    });
  });
});
