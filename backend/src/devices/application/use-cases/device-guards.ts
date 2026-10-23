import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import type { CmsAccountRepository } from '../../../cms-auth/application/ports/cms-account.repository.js';
import type { PasswordHasher } from '../../../cms-auth/application/ports/password-hasher.js';
import { WrongCurrentPasswordError } from '../../../cms-users/domain/cms-user-errors.js';
import { ContractNotFoundError } from '../../../contracts/domain/contract-errors.js';
import {
  ActuatorNotFoundError,
  ControllerNotFoundError,
  DeviceLinkedInNetworkError,
  InvalidGatewayError,
  InvalidNetmaskError,
  IpAddressTakenError,
  IpOutsideNetworkError,
  NetworkNotFoundError,
} from '../../domain/device-errors.js';
import type { Actuator } from '../../domain/actuator.js';
import type { ControllerDevice } from '../../domain/controller-device.js';
import type { SecretCipher } from '../../../shared/application/ports/secret-cipher.js';
import type {
  DeviceNetwork,
  NetworkSettings,
} from '../../domain/device-network.js';
import {
  isGatewayValid,
  isHostInNetwork,
  isNetmask,
} from '../../domain/ipv4.js';
import type { DevicesTransaction } from '../ports/devices-unit-of-work.js';

/** Every device change starts here: later changes to the same contract wait for this one. */
export async function lockActiveContract(
  tx: DevicesTransaction,
  contractId: string,
): Promise<void> {
  await tx.contractLock.lock(contractId);
  if (!(await tx.contracts.findActiveById(contractId))) {
    throw new ContractNotFoundError();
  }
}

/** Controllers and actuators share the site's network: an IP can't repeat across them. */
export async function ensureIpAddressFree(
  tx: DevicesTransaction,
  contractId: string,
  ipAddress: string,
  except: { controllerId?: string; actuatorId?: string } = {},
): Promise<void> {
  const taken =
    (await tx.controllers.existsIpAddress(
      contractId,
      ipAddress,
      except.controllerId,
    )) ||
    (await tx.actuators.existsIpAddress(
      contractId,
      ipAddress,
      except.actuatorId,
    ));
  if (taken) throw new IpAddressTakenError();
}

export async function findController(
  tx: DevicesTransaction,
  contractId: string,
  controllerId: string,
): Promise<ControllerDevice> {
  const controller = await tx.controllers.findById(contractId, controllerId);
  if (!controller) throw new ControllerNotFoundError();
  return controller;
}

export async function findActuator(
  tx: DevicesTransaction,
  contractId: string,
  actuatorId: string,
): Promise<Actuator> {
  const actuator = await tx.actuators.findById(contractId, actuatorId);
  if (!actuator) throw new ActuatorNotFoundError();
  return actuator;
}

export async function findNetwork(
  tx: DevicesTransaction,
  contractId: string,
  networkId: string,
): Promise<DeviceNetwork> {
  const network = await tx.networks.findById(contractId, networkId);
  if (!network) throw new NetworkNotFoundError();
  return network;
}

/** The network a device joins, password decrypted: provisioning data only. */
export async function networkSettings(
  tx: DevicesTransaction,
  contractId: string,
  networkId: string,
  cipher: SecretCipher,
): Promise<NetworkSettings> {
  const network = await findNetwork(tx, contractId, networkId);
  const passwordEncrypted = await tx.networks.findPasswordEncrypted(networkId);
  if (passwordEncrypted === null) throw new NetworkNotFoundError();
  return {
    ssid: network.ssid,
    password: cipher.decrypt(passwordEncrypted),
    netmask: network.netmask,
    gateway: network.gateway,
  };
}

/** The netmask is contiguous and the gateway is a host of the network they define. */
export function ensureNetworkSettings(netmask: string, gateway: string): void {
  if (!isNetmask(netmask)) throw new InvalidNetmaskError();
  if (!isGatewayValid(gateway, netmask)) throw new InvalidGatewayError();
}

/**
 * Checks a device's network and IP when it is created, or its IP or network changes
 * (ADR-0014): the network is the contract's, and the IP is one of its hosts, not its
 * gateway. A device without a network (null) is not checked.
 */
export async function ensureFitsNetwork(
  tx: DevicesTransaction,
  contractId: string,
  networkId: string | null,
  ipAddress: string,
): Promise<void> {
  if (networkId === null) return;
  const network = await findNetwork(tx, contractId, networkId);
  if (!isHostInNetwork(ipAddress, network)) throw new IpOutsideNetworkError();
}

/**
 * Links only join devices on one network, so a linked device can't leave its network
 * (ADR-0014): unlink it first. Links made before networks existed join devices without one,
 * which can't be moved either until unlinked.
 */
export function ensureCanChangeNetwork(
  links: readonly unknown[],
  current: string | null,
  next: string | null | undefined,
): void {
  if (next !== undefined && next !== current && links.length > 0) {
    throw new DeviceLinkedInNetworkError();
  }
}

/**
 * Reading secrets needs more than an open session: the caller confirms their password
 * first, before anything is looked up (ADR-0013).
 */
export async function ensureCallerPassword(
  accounts: CmsAccountRepository,
  passwords: PasswordHasher,
  actor: CmsPrincipal,
  currentPassword: string,
): Promise<void> {
  // An account deleted after its token was issued has no hash: verify still takes its time.
  const account = await accounts.findActiveById(actor.id);
  if (!(await passwords.verify(account?.passwordHash, currentPassword))) {
    throw new WrongCurrentPasswordError();
  }
}
