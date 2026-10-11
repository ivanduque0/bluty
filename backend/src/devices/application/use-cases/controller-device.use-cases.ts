import { randomUUID } from 'node:crypto';
import { Injectable } from '@nestjs/common';
import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import { ContractRepository } from '../../../contracts/application/ports/contract.repository.js';
import { ContractNotFoundError } from '../../../contracts/domain/contract-errors.js';
import { SecretCipher } from '../../../shared/application/ports/secret-cipher.js';
import {
  bleNameFor,
  controllerSnapshot,
  thingNameFor,
  type Connectivity,
  type ControllerDevice,
} from '../../domain/controller-device.js';
import { ControllerNameTakenError } from '../../domain/device-errors.js';
import { newDeviceKey } from '../../domain/device-key.js';
import {
  ControllerDeviceRepository,
  type ControllerChanges,
} from '../ports/controller-device.repository.js';
import { DevicesUnitOfWork } from '../ports/devices-unit-of-work.js';
import {
  ensureIpAddressFree,
  findController,
  lockActiveContract,
} from './device-guards.js';

const ENTITY = 'controller';

export interface ControllerInput {
  name: string;
  description: string | null;
  ipAddress: string;
  connectivity: Connectivity;
}

/** The secret in plain text: returned once, to be provisioned on the ESP32. */
export interface ControllerWithSecret {
  controller: ControllerDevice;
  secret: string;
}

@Injectable()
export class CreateControllerUseCase {
  constructor(
    private readonly unitOfWork: DevicesUnitOfWork,
    private readonly cipher: SecretCipher,
  ) {}

  execute(
    actor: CmsPrincipal,
    contractId: string,
    input: ControllerInput,
  ): Promise<ControllerWithSecret> {
    return this.unitOfWork.run(async (tx) => {
      await lockActiveContract(tx, contractId);
      if (await tx.controllers.existsName(contractId, input.name)) {
        throw new ControllerNameTakenError();
      }
      await ensureIpAddressFree(tx, contractId, input.ipAddress);

      const id = randomUUID();
      const secret = newDeviceKey();
      const controller = await tx.controllers.create({
        ...input,
        id,
        contractId,
        bleName: bleNameFor(id),
        thingName: thingNameFor(id, input.connectivity),
        secretEncrypted: this.cipher.encrypt(secret),
      });
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.create`,
        entityType: ENTITY,
        entityId: id,
        after: controllerSnapshot(controller),
      });
      return { controller, secret };
    });
  }
}

@Injectable()
export class ListControllersUseCase {
  constructor(
    private readonly contracts: ContractRepository,
    private readonly controllers: ControllerDeviceRepository,
  ) {}

  async execute(contractId: string): Promise<ControllerDevice[]> {
    if (!(await this.contracts.findActiveById(contractId))) {
      throw new ContractNotFoundError();
    }
    return this.controllers.listByContract(contractId);
  }
}

@Injectable()
export class UpdateControllerUseCase {
  constructor(private readonly unitOfWork: DevicesUnitOfWork) {}

  execute(
    actor: CmsPrincipal,
    contractId: string,
    controllerId: string,
    input: Partial<ControllerInput>,
  ): Promise<ControllerDevice> {
    return this.unitOfWork.run(async (tx) => {
      await lockActiveContract(tx, contractId);
      const before = await findController(tx, contractId, controllerId);
      if (
        input.name !== undefined &&
        (await tx.controllers.existsName(contractId, input.name, controllerId))
      ) {
        throw new ControllerNameTakenError();
      }
      if (input.ipAddress !== undefined) {
        await ensureIpAddressFree(tx, contractId, input.ipAddress, {
          controllerId,
        });
      }

      const changes: ControllerChanges = { ...input };
      if (input.connectivity !== undefined) {
        changes.thingName = thingNameFor(controllerId, input.connectivity);
      }
      const after = await tx.controllers.update(controllerId, changes);
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.update`,
        entityType: ENTITY,
        entityId: controllerId,
        before: controllerSnapshot(before),
        after: controllerSnapshot(after),
      });
      return after;
    });
  }
}

/**
 * Replaces the controller's secret, e.g. after removing a member who could have extracted
 * it from their phone (ADR-0004). Apps get the new one on their next sync; the device needs
 * it provisioned (pushed over MQTT once that exists, or on site).
 */
@Injectable()
export class RotateControllerSecretUseCase {
  constructor(
    private readonly unitOfWork: DevicesUnitOfWork,
    private readonly cipher: SecretCipher,
  ) {}

  execute(
    actor: CmsPrincipal,
    contractId: string,
    controllerId: string,
  ): Promise<string> {
    return this.unitOfWork.run(async (tx) => {
      await lockActiveContract(tx, contractId);
      await findController(tx, contractId, controllerId);

      const secret = newDeviceKey();
      await tx.controllers.replaceSecret(
        controllerId,
        this.cipher.encrypt(secret),
      );
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.rotate_secret`,
        entityType: ENTITY,
        entityId: controllerId,
      });
      return secret;
    });
  }
}

/** Deletes the controller and its links to actuators. */
@Injectable()
export class DeleteControllerUseCase {
  constructor(private readonly unitOfWork: DevicesUnitOfWork) {}

  async execute(
    actor: CmsPrincipal,
    contractId: string,
    controllerId: string,
  ): Promise<void> {
    await this.unitOfWork.run(async (tx) => {
      await lockActiveContract(tx, contractId);
      const controller = await findController(tx, contractId, controllerId);

      await tx.controllers.delete(controllerId);
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.delete`,
        entityType: ENTITY,
        entityId: controllerId,
        before: controllerSnapshot(controller),
      });
    });
  }
}
