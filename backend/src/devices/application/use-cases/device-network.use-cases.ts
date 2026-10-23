import { Injectable } from '@nestjs/common';
import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import { CmsAccountRepository } from '../../../cms-auth/application/ports/cms-account.repository.js';
import { PasswordHasher } from '../../../cms-auth/application/ports/password-hasher.js';
import { ContractRepository } from '../../../contracts/application/ports/contract.repository.js';
import { ContractNotFoundError } from '../../../contracts/domain/contract-errors.js';
import { SecretCipher } from '../../../shared/application/ports/secret-cipher.js';
import {
  DeviceIpOutsideNetworkError,
  NetworkInUseError,
  NetworkNameTakenError,
  NetworkNotFoundError,
} from '../../domain/device-errors.js';
import {
  deviceNetworkSnapshot,
  type DeviceNetwork,
} from '../../domain/device-network.js';
import { isHostInNetwork } from '../../domain/ipv4.js';
import {
  DeviceNetworkRepository,
  type DeviceNetworkChanges,
} from '../ports/device-network.repository.js';
import {
  DevicesUnitOfWork,
  type DevicesTransaction,
} from '../ports/devices-unit-of-work.js';
import {
  ensureCallerPassword,
  ensureNetworkSettings,
  findNetwork,
  lockActiveContract,
} from './device-guards.js';

const ENTITY = 'device_network';

export interface DeviceNetworkInput {
  name: string;
  ssid: string;
  /** In plain text: stored encrypted, never returned but through "view password". */
  password: string;
  netmask: string;
  gateway: string;
}

@Injectable()
export class CreateDeviceNetworkUseCase {
  constructor(
    private readonly unitOfWork: DevicesUnitOfWork,
    private readonly cipher: SecretCipher,
  ) {}

  execute(
    actor: CmsPrincipal,
    contractId: string,
    input: DeviceNetworkInput,
  ): Promise<DeviceNetwork> {
    return this.unitOfWork.run(async (tx) => {
      await lockActiveContract(tx, contractId);
      if (await tx.networks.existsName(contractId, input.name)) {
        throw new NetworkNameTakenError();
      }
      ensureNetworkSettings(input.netmask, input.gateway);

      const { password, ...settings } = input;
      const network = await tx.networks.create({
        ...settings,
        contractId,
        passwordEncrypted: this.cipher.encrypt(password),
      });
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.create`,
        entityType: ENTITY,
        entityId: network.id,
        after: deviceNetworkSnapshot(network),
      });
      return network;
    });
  }
}

@Injectable()
export class ListDeviceNetworksUseCase {
  constructor(
    private readonly contracts: ContractRepository,
    private readonly networks: DeviceNetworkRepository,
  ) {}

  async execute(contractId: string): Promise<DeviceNetwork[]> {
    if (!(await this.contracts.findActiveById(contractId))) {
      throw new ContractNotFoundError();
    }
    return this.networks.listByContract(contractId);
  }
}

/**
 * Every field is optional; the password is replaced only when sent, and the audit entry
 * only says it changed. A new netmask or gateway must keep every anchored device inside.
 */
@Injectable()
export class UpdateDeviceNetworkUseCase {
  constructor(
    private readonly unitOfWork: DevicesUnitOfWork,
    private readonly cipher: SecretCipher,
  ) {}

  execute(
    actor: CmsPrincipal,
    contractId: string,
    networkId: string,
    input: Partial<DeviceNetworkInput>,
  ): Promise<DeviceNetwork> {
    return this.unitOfWork.run(async (tx) => {
      await lockActiveContract(tx, contractId);
      const before = await findNetwork(tx, contractId, networkId);
      if (
        input.name !== undefined &&
        (await tx.networks.existsName(contractId, input.name, networkId))
      ) {
        throw new NetworkNameTakenError();
      }
      const { password, ...settings } = input;
      const netmask = settings.netmask ?? before.netmask;
      const gateway = settings.gateway ?? before.gateway;
      if (settings.netmask !== undefined || settings.gateway !== undefined) {
        ensureNetworkSettings(netmask, gateway);
        await ensureDevicesStayInside(tx, networkId, { netmask, gateway });
      }

      const changes: DeviceNetworkChanges = { ...settings };
      if (password !== undefined) {
        changes.passwordEncrypted = this.cipher.encrypt(password);
      }
      const after = await tx.networks.update(networkId, changes);
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.update`,
        entityType: ENTITY,
        entityId: networkId,
        before: deviceNetworkSnapshot(before),
        after: {
          ...deviceNetworkSnapshot(after),
          ...(password !== undefined && { passwordChanged: true }),
        },
      });
      return after;
    });
  }
}

async function ensureDevicesStayInside(
  tx: DevicesTransaction,
  networkId: string,
  network: { netmask: string; gateway: string },
): Promise<void> {
  const devices = [
    ...(await tx.controllers.listByNetwork(networkId)),
    ...(await tx.actuators.listByNetwork(networkId)),
  ];
  if (devices.some((device) => !isHostInNetwork(device.ipAddress, network))) {
    throw new DeviceIpOutsideNetworkError();
  }
}

/** Only an empty network: its devices must be moved to another one first. */
@Injectable()
export class DeleteDeviceNetworkUseCase {
  constructor(private readonly unitOfWork: DevicesUnitOfWork) {}

  async execute(
    actor: CmsPrincipal,
    contractId: string,
    networkId: string,
  ): Promise<void> {
    await this.unitOfWork.run(async (tx) => {
      await lockActiveContract(tx, contractId);
      const network = await findNetwork(tx, contractId, networkId);
      if (
        (await tx.controllers.listByNetwork(networkId)).length > 0 ||
        (await tx.actuators.listByNetwork(networkId)).length > 0
      ) {
        throw new NetworkInUseError();
      }

      await tx.networks.delete(networkId);
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.delete`,
        entityType: ENTITY,
        entityId: networkId,
        before: deviceNetworkSnapshot(network),
      });
    });
  }
}

/**
 * A network's Wi-Fi password on its own, e.g. to set up the access point or connect a
 * laptop (ADR-0014), under ADR-0013's controls: the caller's password first; audited,
 * without the value.
 */
@Injectable()
export class ViewDeviceNetworkPasswordUseCase {
  constructor(
    private readonly unitOfWork: DevicesUnitOfWork,
    private readonly cipher: SecretCipher,
    private readonly accounts: CmsAccountRepository,
    private readonly passwords: PasswordHasher,
  ) {}

  async execute(
    actor: CmsPrincipal,
    contractId: string,
    networkId: string,
    currentPassword: string,
  ): Promise<string> {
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
      await findNetwork(tx, contractId, networkId);
      const passwordEncrypted =
        await tx.networks.findPasswordEncrypted(networkId);
      if (passwordEncrypted === null) throw new NetworkNotFoundError();

      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.view_password`,
        entityType: ENTITY,
        entityId: networkId,
      });
      return this.cipher.decrypt(passwordEncrypted);
    });
  }
}
