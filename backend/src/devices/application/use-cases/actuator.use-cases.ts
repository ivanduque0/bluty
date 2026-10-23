import { Injectable } from '@nestjs/common';
import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import { CmsAccountRepository } from '../../../cms-auth/application/ports/cms-account.repository.js';
import { PasswordHasher } from '../../../cms-auth/application/ports/password-hasher.js';
import { ContractRepository } from '../../../contracts/application/ports/contract.repository.js';
import { ContractNotFoundError } from '../../../contracts/domain/contract-errors.js';
import { GateNotFoundError } from '../../../gates/domain/gate-errors.js';
import { SecretCipher } from '../../../shared/application/ports/secret-cipher.js';
import { actuatorSnapshot, type Actuator } from '../../domain/actuator.js';
import {
  DeviceWithoutNetworkError,
  GateAlreadyHasActuatorError,
} from '../../domain/device-errors.js';
import type { NetworkSettings } from '../../domain/device-network.js';
import {
  ActuatorRepository,
  type ActuatorChanges,
} from '../ports/actuator.repository.js';
import { DevicesUnitOfWork } from '../ports/devices-unit-of-work.js';
import {
  ensureCallerPassword,
  ensureCanChangeNetwork,
  ensureFitsNetwork,
  ensureIpAddressFree,
  findActuator,
  lockActiveContract,
  networkSettings,
} from './device-guards.js';

const ENTITY = 'actuator';

@Injectable()
export class CreateActuatorUseCase {
  constructor(private readonly unitOfWork: DevicesUnitOfWork) {}

  execute(
    actor: CmsPrincipal,
    contractId: string,
    input: { gateId: string; ipAddress: string; networkId?: string | null },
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
      const networkId = input.networkId ?? null;
      await ensureFitsNetwork(tx, contractId, networkId, input.ipAddress);

      const actuator = await tx.actuators.create({
        ...input,
        networkId,
        contractId,
      });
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

/**
 * Only the IP and the network can change: to move an actuator to another gate, delete it
 * and add a new one.
 */
@Injectable()
export class UpdateActuatorUseCase {
  constructor(private readonly unitOfWork: DevicesUnitOfWork) {}

  execute(
    actor: CmsPrincipal,
    contractId: string,
    actuatorId: string,
    input: ActuatorChanges,
  ): Promise<Actuator> {
    return this.unitOfWork.run(async (tx) => {
      await lockActiveContract(tx, contractId);
      const before = await findActuator(tx, contractId, actuatorId);
      if (input.ipAddress !== undefined) {
        await ensureIpAddressFree(tx, contractId, input.ipAddress, {
          actuatorId,
        });
      }
      ensureCanChangeNetwork(
        await tx.links.listForActuator(actuatorId),
        before.networkId,
        input.networkId,
      );
      if (input.ipAddress !== undefined || input.networkId !== undefined) {
        await ensureFitsNetwork(
          tx,
          contractId,
          input.networkId === undefined ? before.networkId : input.networkId,
          input.ipAddress ?? before.ipAddress,
        );
      }

      const after = await tx.actuators.update(actuatorId, input);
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

/** What the actuator image script needs (ADR-0014). */
export interface ActuatorProvisioning {
  actuatorId: string;
  ipAddress: string;
  network: NetworkSettings;
  /** The controllers that drive it, with their pair's key; sorted by controller id. */
  controllers: { controllerId: string; ipAddress: string; localKey: string }[];
}

/**
 * The actuator's IP, network and pair keys, to (re)provision the ESP-01 without rotating
 * any key (ADR-0014), under ADR-0013's controls: the caller's password first; audited,
 * without secrets. An actuator without a network can't be provisioned.
 */
@Injectable()
export class GetActuatorProvisioningUseCase {
  constructor(
    private readonly unitOfWork: DevicesUnitOfWork,
    private readonly cipher: SecretCipher,
    private readonly accounts: CmsAccountRepository,
    private readonly passwords: PasswordHasher,
  ) {}

  async execute(
    actor: CmsPrincipal,
    contractId: string,
    actuatorId: string,
    currentPassword: string,
  ): Promise<ActuatorProvisioning> {
    await ensureCallerPassword(
      this.accounts,
      this.passwords,
      actor,
      currentPassword,
    );

    return this.unitOfWork.run(async (tx) => {
      if (!(await tx.contracts.findActiveById(contractId))) {
        throw new ContractNotFoundError();
      }
      const actuator = await findActuator(tx, contractId, actuatorId);
      if (actuator.networkId === null) throw new DeviceWithoutNetworkError();
      const network = await networkSettings(
        tx,
        contractId,
        actuator.networkId,
        this.cipher,
      );

      const controllers: ActuatorProvisioning['controllers'] = [];
      for (const link of await tx.links.listForActuator(actuatorId)) {
        const controller = await tx.controllers.findById(
          contractId,
          link.controllerId,
        );
        const keyEncrypted = await tx.links.findKeyEncrypted(
          link.controllerId,
          actuatorId,
        );
        if (controller && keyEncrypted !== null) {
          controllers.push({
            controllerId: controller.id,
            ipAddress: controller.ipAddress,
            localKey: this.cipher.decrypt(keyEncrypted),
          });
        }
      }
      controllers.sort((a, b) =>
        a.controllerId < b.controllerId
          ? -1
          : a.controllerId > b.controllerId
            ? 1
            : 0,
      );

      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.view_provisioning`,
        entityType: ENTITY,
        entityId: actuatorId,
      });
      return {
        actuatorId,
        ipAddress: actuator.ipAddress,
        network,
        controllers,
      };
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
