import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import { GateNotFoundError } from '../../../gates/domain/gate-errors.js';
import {
  ActuatorNotFoundError,
  GateAlreadyHasActuatorError,
  IpAddressTakenError,
} from '../../domain/device-errors.js';
import {
  createDevicesTestKit,
  type DevicesTestKit,
} from '../testing/in-memory-devices.js';
import {
  CreateActuatorUseCase,
  DeleteActuatorUseCase,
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

    await update.execute(actor, kit.contract.id, actuator.id, '192.168.1.20');
    const moved = await update.execute(
      actor,
      kit.contract.id,
      actuator.id,
      '192.168.1.30',
    );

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
});
