import { Injectable } from '@nestjs/common';
import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import { ContractRepository } from '../../../contracts/application/ports/contract.repository.js';
import { ContractNotFoundError } from '../../../contracts/domain/contract-errors.js';
import { SecretCipher } from '../../../shared/application/ports/secret-cipher.js';
import {
  ControllerNotFoundError,
  DeviceLinkExistsError,
  DeviceLinkNotFoundError,
  DeviceWithoutNetworkError,
  DifferentNetworkError,
} from '../../domain/device-errors.js';
import { newDeviceKey } from '../../domain/device-key.js';
import type { DeviceLink } from '../../domain/device-link.js';
import { ControllerDeviceRepository } from '../ports/controller-device.repository.js';
import { DeviceLinkRepository } from '../ports/device-link.repository.js';
import { DevicesUnitOfWork } from '../ports/devices-unit-of-work.js';
import {
  findActuator,
  findController,
  lockActiveContract,
} from './device-guards.js';

/** Links are audited on the controller: they have no id of their own. */
const ENTITY = 'controller';

/** The pair's key in plain text: returned once, to be provisioned on both devices. */
export interface DeviceLinkWithKey {
  link: DeviceLink;
  localKey: string;
}

/**
 * A controller reaches its actuators over their shared network, so both must be on the
 * same one (ADR-0014). Links made before networks existed are left as they are.
 */
@Injectable()
export class LinkActuatorUseCase {
  constructor(
    private readonly unitOfWork: DevicesUnitOfWork,
    private readonly cipher: SecretCipher,
  ) {}

  execute(
    actor: CmsPrincipal,
    contractId: string,
    controllerId: string,
    actuatorId: string,
  ): Promise<DeviceLinkWithKey> {
    return this.unitOfWork.run(async (tx) => {
      await lockActiveContract(tx, contractId);
      const controller = await findController(tx, contractId, controllerId);
      const actuator = await findActuator(tx, contractId, actuatorId);
      if (await tx.links.find(controllerId, actuatorId)) {
        throw new DeviceLinkExistsError();
      }
      if (controller.networkId === null || actuator.networkId === null) {
        throw new DeviceWithoutNetworkError();
      }
      if (controller.networkId !== actuator.networkId) {
        throw new DifferentNetworkError();
      }

      const localKey = newDeviceKey();
      const link = await tx.links.create({
        controllerId,
        actuatorId,
        localKeyEncrypted: this.cipher.encrypt(localKey),
      });
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.link_actuator`,
        entityType: ENTITY,
        entityId: controllerId,
        after: { actuatorId },
      });
      return { link, localKey };
    });
  }
}

@Injectable()
export class ListDeviceLinksUseCase {
  constructor(
    private readonly contracts: ContractRepository,
    private readonly controllers: ControllerDeviceRepository,
    private readonly links: DeviceLinkRepository,
  ) {}

  async execute(
    contractId: string,
    controllerId: string,
  ): Promise<DeviceLink[]> {
    if (!(await this.contracts.findActiveById(contractId))) {
      throw new ContractNotFoundError();
    }
    if (!(await this.controllers.findById(contractId, controllerId))) {
      throw new ControllerNotFoundError();
    }
    return this.links.listForController(controllerId);
  }
}

/** New key for one pair, e.g. after replacing one of the devices. */
@Injectable()
export class RotateDeviceLinkKeyUseCase {
  constructor(
    private readonly unitOfWork: DevicesUnitOfWork,
    private readonly cipher: SecretCipher,
  ) {}

  execute(
    actor: CmsPrincipal,
    contractId: string,
    controllerId: string,
    actuatorId: string,
  ): Promise<string> {
    return this.unitOfWork.run(async (tx) => {
      await lockActiveContract(tx, contractId);
      await findController(tx, contractId, controllerId);
      if (!(await tx.links.find(controllerId, actuatorId))) {
        throw new DeviceLinkNotFoundError();
      }

      const localKey = newDeviceKey();
      await tx.links.replaceKey(
        controllerId,
        actuatorId,
        this.cipher.encrypt(localKey),
      );
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.rotate_link_key`,
        entityType: ENTITY,
        entityId: controllerId,
        after: { actuatorId },
      });
      return localKey;
    });
  }
}

@Injectable()
export class UnlinkActuatorUseCase {
  constructor(private readonly unitOfWork: DevicesUnitOfWork) {}

  async execute(
    actor: CmsPrincipal,
    contractId: string,
    controllerId: string,
    actuatorId: string,
  ): Promise<void> {
    await this.unitOfWork.run(async (tx) => {
      await lockActiveContract(tx, contractId);
      await findController(tx, contractId, controllerId);
      if (!(await tx.links.find(controllerId, actuatorId))) {
        throw new DeviceLinkNotFoundError();
      }

      await tx.links.delete(controllerId, actuatorId);
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.unlink_actuator`,
        entityType: ENTITY,
        entityId: controllerId,
        before: { actuatorId },
      });
    });
  }
}
