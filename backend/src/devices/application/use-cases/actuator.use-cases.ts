import { Injectable } from '@nestjs/common';
import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import { ContractRepository } from '../../../contracts/application/ports/contract.repository.js';
import { ContractNotFoundError } from '../../../contracts/domain/contract-errors.js';
import { GateNotFoundError } from '../../../gates/domain/gate-errors.js';
import { actuatorSnapshot, type Actuator } from '../../domain/actuator.js';
import { GateAlreadyHasActuatorError } from '../../domain/device-errors.js';
import { ActuatorRepository } from '../ports/actuator.repository.js';
import { DevicesUnitOfWork } from '../ports/devices-unit-of-work.js';
import {
  ensureIpAddressFree,
  findActuator,
  lockActiveContract,
} from './device-guards.js';

const ENTITY = 'actuator';

@Injectable()
export class CreateActuatorUseCase {
  constructor(private readonly unitOfWork: DevicesUnitOfWork) {}

  execute(
    actor: CmsPrincipal,
    contractId: string,
    input: { gateId: string; ipAddress: string },
  ): Promise<Actuator> {
    return this.unitOfWork.run(async (tx) => {
      await lockActiveContract(tx, contractId);
      // Same row lock as deleting the gate, so the gate can't be deleted meanwhile.
      if (!(await tx.gates.lockActiveById(contractId, input.gateId))) {
        throw new GateNotFoundError();
      }
      if (await tx.gates.hasActuator(input.gateId)) {
        throw new GateAlreadyHasActuatorError();
      }
      await ensureIpAddressFree(tx, contractId, input.ipAddress);

      const actuator = await tx.actuators.create({ ...input, contractId });
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.create`,
        entityType: ENTITY,
        entityId: actuator.id,
        after: actuatorSnapshot(actuator),
      });
      return actuator;
    });
  }
}

@Injectable()
export class ListActuatorsUseCase {
  constructor(
    private readonly contracts: ContractRepository,
    private readonly actuators: ActuatorRepository,
  ) {}

  async execute(contractId: string): Promise<Actuator[]> {
    if (!(await this.contracts.findActiveById(contractId))) {
      throw new ContractNotFoundError();
    }
    return this.actuators.listByContract(contractId);
  }
}

/** Only the IP can change: to move an actuator to another gate, delete it and add a new one. */
@Injectable()
export class UpdateActuatorUseCase {
  constructor(private readonly unitOfWork: DevicesUnitOfWork) {}

  execute(
    actor: CmsPrincipal,
    contractId: string,
    actuatorId: string,
    ipAddress: string,
  ): Promise<Actuator> {
    return this.unitOfWork.run(async (tx) => {
      await lockActiveContract(tx, contractId);
      const before = await findActuator(tx, contractId, actuatorId);
      await ensureIpAddressFree(tx, contractId, ipAddress, { actuatorId });

      const after = await tx.actuators.updateIpAddress(actuatorId, ipAddress);
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.update`,
        entityType: ENTITY,
        entityId: actuatorId,
        before: actuatorSnapshot(before),
        after: actuatorSnapshot(after),
      });
      return after;
    });
  }
}

/** Deletes the actuator and its links; its gate can then be deleted. */
@Injectable()
export class DeleteActuatorUseCase {
  constructor(private readonly unitOfWork: DevicesUnitOfWork) {}

  async execute(
    actor: CmsPrincipal,
    contractId: string,
    actuatorId: string,
  ): Promise<void> {
    await this.unitOfWork.run(async (tx) => {
      await lockActiveContract(tx, contractId);
      const actuator = await findActuator(tx, contractId, actuatorId);

      await tx.actuators.delete(actuatorId);
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.delete`,
        entityType: ENTITY,
        entityId: actuatorId,
        before: actuatorSnapshot(actuator),
      });
    });
  }
}
