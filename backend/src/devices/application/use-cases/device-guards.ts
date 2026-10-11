import { ContractNotFoundError } from '../../../contracts/domain/contract-errors.js';
import {
  ActuatorNotFoundError,
  ControllerNotFoundError,
  IpAddressTakenError,
} from '../../domain/device-errors.js';
import type { Actuator } from '../../domain/actuator.js';
import type { ControllerDevice } from '../../domain/controller-device.js';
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
