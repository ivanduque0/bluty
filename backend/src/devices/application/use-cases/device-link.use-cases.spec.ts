import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import type { Actuator } from '../../domain/actuator.js';
import type { ControllerDevice } from '../../domain/controller-device.js';
import {
  ActuatorNotFoundError,
  DeviceLinkExistsError,
  DeviceLinkNotFoundError,
  DeviceWithoutNetworkError,
  DifferentNetworkError,
} from '../../domain/device-errors.js';
import type { DeviceNetwork } from '../../domain/device-network.js';
import {
  createDevicesTestKit,
  seedNetwork,
  type DevicesTestKit,
} from '../testing/in-memory-devices.js';
import { CreateActuatorUseCase } from './actuator.use-cases.js';
import { CreateControllerUseCase } from './controller-device.use-cases.js';
import {
  LinkActuatorUseCase,
  ListDeviceLinksUseCase,
  RotateDeviceLinkKeyUseCase,
  UnlinkActuatorUseCase,
} from './device-link.use-cases.js';

const actor: CmsPrincipal = { id: 'staff-1', role: 'staff' };

describe('device link use cases', () => {
  let kit: DevicesTestKit;
  let link: LinkActuatorUseCase;
  let controller: ControllerDevice;
  let actuator: Actuator;
  let building: DeviceNetwork;

  beforeEach(async () => {
    kit = await createDevicesTestKit();
    building = await seedNetwork(kit);
    link = new LinkActuatorUseCase(kit.unitOfWork, kit.cipher);
    ({ controller } = await new CreateControllerUseCase(
      kit.unitOfWork,
      kit.cipher,
    ).execute(actor, kit.contract.id, {
      name: 'Lobby',
      description: null,
      ipAddress: '192.168.1.10',
      networkId: building.id,
      connectivity: 'online',
    }));
    actuator = await new CreateActuatorUseCase(kit.unitOfWork).execute(
      actor,
      kit.contract.id,
      {
        gateId: kit.gate.main.id,
        ipAddress: '192.168.1.20',
        networkId: building.id,
      },
    );
  });

  it('links a controller to an actuator with a new encrypted key, audited on the controller', async () => {
    const { link: created, localKey } = await link.execute(
      actor,
      kit.contract.id,
      controller.id,
      actuator.id,
    );

    expect(created).toMatchObject({
      controllerId: controller.id,
      actuatorId: actuator.id,
    });
    expect(localKey).toMatch(/^[A-Za-z0-9_-]{43}$/);
    expect(
      kit.links.rows.get(`${controller.id}/${actuator.id}`)?.localKeyEncrypted,
    ).toBe(`encrypted(${localKey})`);
    const entry = kit.audit.entries.at(-1);
    expect(entry).toMatchObject({
      action: 'controller.link_actuator',
      entityId: controller.id,
      after: { actuatorId: actuator.id },
    });
    expect(JSON.stringify(entry)).not.toContain(localKey);
  });

  it('rejects linking twice and actuators of another contract', async () => {
    await link.execute(actor, kit.contract.id, controller.id, actuator.id);
    const other = await kit.contracts.create({
      ...kit.contract,
      name: 'Other',
    });
    const foreignGate = await kit.gates.create({
      contractId: other.id,
      name: 'Foreign',
      type: 'vehicle',
    });
    const foreign = await kit.actuators.create({
      contractId: other.id,
      gateId: foreignGate.id,
      ipAddress: '192.168.1.20',
      networkId: null,
    });

    await expect(
      link.execute(actor, kit.contract.id, controller.id, actuator.id),
    ).rejects.toBeInstanceOf(DeviceLinkExistsError);
    await expect(
      link.execute(actor, kit.contract.id, controller.id, foreign.id),
    ).rejects.toBeInstanceOf(ActuatorNotFoundError);
  });

  it('lists, rotates the key of, and unlinks a pair', async () => {
    const { localKey } = await link.execute(
      actor,
      kit.contract.id,
      controller.id,
      actuator.id,
    );
    const list = new ListDeviceLinksUseCase(
      kit.contracts,
      kit.controllers,
      kit.links,
    );

    expect(
      (await list.execute(kit.contract.id, controller.id)).map(
        (l) => l.actuatorId,
      ),
    ).toEqual([actuator.id]);

    const rotated = await new RotateDeviceLinkKeyUseCase(
      kit.unitOfWork,
      kit.cipher,
    ).execute(actor, kit.contract.id, controller.id, actuator.id);
    expect(rotated).not.toBe(localKey);
    expect(
      kit.links.rows.get(`${controller.id}/${actuator.id}`)?.localKeyEncrypted,
    ).toBe(`encrypted(${rotated})`);

    const unlink = new UnlinkActuatorUseCase(kit.unitOfWork);
    await unlink.execute(actor, kit.contract.id, controller.id, actuator.id);
    expect(await list.execute(kit.contract.id, controller.id)).toEqual([]);
    await expect(
      unlink.execute(actor, kit.contract.id, controller.id, actuator.id),
    ).rejects.toBeInstanceOf(DeviceLinkNotFoundError);
    expect(kit.audit.entries.map((e) => e.action).slice(-3)).toEqual([
      'controller.link_actuator',
      'controller.rotate_link_key',
      'controller.unlink_actuator',
    ]);
  });

  describe('networks (ADR-0014)', () => {
    it('refuses to link a controller and an actuator on different networks', async () => {
      const entrance = await seedNetwork(kit, {
        name: 'Entrance',
        gateway: '10.0.0.1',
      });
      const gate = await kit.actuators.create({
        contractId: kit.contract.id,
        gateId: kit.gate.side.id,
        ipAddress: '10.0.0.20',
        networkId: entrance.id,
      });
      const audited = kit.audit.entries.length;

      await expect(
        link.execute(actor, kit.contract.id, controller.id, gate.id),
      ).rejects.toThrow(DifferentNetworkError);
      expect(kit.links.rows.size).toBe(0);
      expect(kit.audit.entries).toHaveLength(audited);
    });

    it('refuses to link when either device has no network', async () => {
      const unanchored = await kit.actuators.create({
        contractId: kit.contract.id,
        gateId: kit.gate.side.id,
        ipAddress: '192.168.1.21',
        networkId: null,
      });
      await expect(
        link.execute(actor, kit.contract.id, controller.id, unanchored.id),
      ).rejects.toThrow(DeviceWithoutNetworkError);

      await kit.controllers.update(controller.id, { networkId: null });
      await expect(
        link.execute(actor, kit.contract.id, controller.id, actuator.id),
      ).rejects.toThrow(DeviceWithoutNetworkError);
      await expect(
        link.execute(actor, kit.contract.id, controller.id, unanchored.id),
      ).rejects.toThrow(DeviceWithoutNetworkError);
      expect(kit.links.rows.size).toBe(0);
    });

    it('leaves links made before networks alone: their key can be rotated and they can be removed', async () => {
      await kit.controllers.update(controller.id, { networkId: null });
      await kit.actuators.update(actuator.id, { networkId: null });
      await kit.links.create({
        controllerId: controller.id,
        actuatorId: actuator.id,
        localKeyEncrypted: 'encrypted(old)',
      });

      const rotated = await new RotateDeviceLinkKeyUseCase(
        kit.unitOfWork,
        kit.cipher,
      ).execute(actor, kit.contract.id, controller.id, actuator.id);
      expect(
        kit.links.rows.get(`${controller.id}/${actuator.id}`)
          ?.localKeyEncrypted,
      ).toBe(`encrypted(${rotated})`);
      await new UnlinkActuatorUseCase(kit.unitOfWork).execute(
        actor,
        kit.contract.id,
        controller.id,
        actuator.id,
      );
      expect(kit.links.rows.size).toBe(0);
    });
  });
});
