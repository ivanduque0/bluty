import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import type { Actuator } from '../../domain/actuator.js';
import type { ControllerDevice } from '../../domain/controller-device.js';
import {
  ActuatorNotFoundError,
  DeviceLinkExistsError,
  DeviceLinkNotFoundError,
} from '../../domain/device-errors.js';
import {
  createDevicesTestKit,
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

  beforeEach(async () => {
    kit = await createDevicesTestKit();
    link = new LinkActuatorUseCase(kit.unitOfWork, kit.cipher);
    ({ controller } = await new CreateControllerUseCase(
      kit.unitOfWork,
      kit.cipher,
    ).execute(actor, kit.contract.id, {
      name: 'Lobby',
      description: null,
      ipAddress: '192.168.1.10',
      connectivity: 'online',
    }));
    actuator = await new CreateActuatorUseCase(kit.unitOfWork).execute(
      actor,
      kit.contract.id,
      { gateId: kit.gate.main.id, ipAddress: '192.168.1.20' },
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
    });
    const foreign = await kit.actuators.create({
      contractId: other.id,
      gateId: foreignGate.id,
      ipAddress: '192.168.1.20',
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
});
