import { randomUUID } from 'node:crypto';
import { Injectable } from '@nestjs/common';
import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import { CmsAccountRepository } from '../../../cms-auth/application/ports/cms-account.repository.js';
import { PasswordHasher } from '../../../cms-auth/application/ports/password-hasher.js';
import { ContractRepository } from '../../../contracts/application/ports/contract.repository.js';
import { ContractNotFoundError } from '../../../contracts/domain/contract-errors.js';
import { SecretCipher } from '../../../shared/application/ports/secret-cipher.js';
import type { NetworkSettings } from '../../domain/device-network.js';
import {
  bleNameFor,
  controllerSnapshot,
  thingNameFor,
  type Connectivity,
  type ControllerDevice,
} from '../../domain/controller-device.js';
import {
  ControllerNameTakenError,
  ControllerNotFoundError,
  DeviceWithoutNetworkError,
} from '../../domain/device-errors.js';
import { newDeviceKey } from '../../domain/device-key.js';
import {
  ControllerDeviceRepository,
  type ControllerChanges,
} from '../ports/controller-device.repository.js';
import { DevicesUnitOfWork } from '../ports/devices-unit-of-work.js';
import {
  ensureCallerPassword,
  ensureCanChangeNetwork,
  ensureFitsNetwork,
  ensureIpAddressFree,
  findController,
  lockActiveContract,
  networkSettings,
} from './device-guards.js';

const ENTITY = 'controller';

export interface ControllerInput {
  name: string;
  description: string | null;
  ipAddress: string;
  /** Device network it joins (ADR-0014); optional so devices can still be added without. */
  networkId?: string | null;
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
      const networkId = input.networkId ?? null;
      await ensureFitsNetwork(tx, contractId, networkId, input.ipAddress);

      const id = randomUUID();
      const secret = newDeviceKey();
      const controller = await tx.controllers.create({
        ...input,
        networkId,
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
      ensureCanChangeNetwork(
        await tx.links.listForController(controllerId),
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

/** One actuator the controller drives, with their pair's key (ADR-0014). */
export interface ProvisionedActuator {
  actuatorId: string;
  gateId: string;
  ipAddress: string;
  localKey: string;
}

/** What tools/provision.py needs to build the controller's NVS image (ADR-0012, ADR-0014). */
export interface ControllerProvisioning {
  controllerId: string;
  secret: string;
  connectivity: Connectivity;
  gateIds: string[];
  ipAddress: string;
  network: NetworkSettings;
  /** Sorted by gate id. */
  actuators: ProvisionedActuator[];
}

/**
 * The controller's current secret, gates, network and pair keys, to (re)provision the
 * device without rotating anything, so no phone has to sync again and no actuator has to
 * be reflashed (ADR-0013, ADR-0014). The caller confirms their password first; audited,
 * without secrets. A controller without a network can't be provisioned.
 */
@Injectable()
export class GetControllerProvisioningUseCase {
  constructor(
    private readonly unitOfWork: DevicesUnitOfWork,
    private readonly cipher: SecretCipher,
    private readonly accounts: CmsAccountRepository,
    private readonly passwords: PasswordHasher,
  ) {}

  async execute(
    actor: CmsPrincipal,
    contractId: string,
    controllerId: string,
    currentPassword: string,
  ): Promise<ControllerProvisioning> {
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
      const controller = await findController(tx, contractId, controllerId);
      const secretEncrypted =
        await tx.controllers.findSecretEncrypted(controllerId);
      if (secretEncrypted === null) throw new ControllerNotFoundError();
      if (controller.networkId === null) throw new DeviceWithoutNetworkError();
      const network = await networkSettings(
        tx,
        contractId,
        controller.networkId,
        this.cipher,
      );

      // The same gates /app/sync gives the phones: those of the actuators it's linked to.
      const actuators: ProvisionedActuator[] = [];
      for (const link of await tx.links.listForController(controllerId)) {
        const actuator = await tx.actuators.findById(
          contractId,
          link.actuatorId,
        );
        const keyEncrypted = await tx.links.findKeyEncrypted(
          controllerId,
          link.actuatorId,
        );
        if (actuator && keyEncrypted !== null) {
          actuators.push({
            actuatorId: actuator.id,
            gateId: actuator.gateId,
            ipAddress: actuator.ipAddress,
            localKey: this.cipher.decrypt(keyEncrypted),
          });
        }
      }
      actuators.sort((a, b) => compare(a.gateId, b.gateId));

      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.view_provisioning`,
        entityType: ENTITY,
        entityId: controllerId,
      });
      return {
        controllerId,
        secret: this.cipher.decrypt(secretEncrypted),
        connectivity: controller.connectivity,
        gateIds: actuators.map((a) => a.gateId),
        ipAddress: controller.ipAddress,
        network,
        actuators,
      };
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

/** Code-unit order, like Array.prototype.sort's default. */
function compare(a: string, b: string): number {
  return a < b ? -1 : a > b ? 1 : 0;
}
