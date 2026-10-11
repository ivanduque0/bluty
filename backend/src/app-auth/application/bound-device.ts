import { DeviceMismatchError } from '../domain/app-auth-errors.js';
import type { UserDevice } from '../domain/user-device.js';
import type { AppPrincipal } from './ports/app-access-token-issuer.js';
import type { UserDeviceRepository } from './ports/user-device.repository.js';

/**
 * Checks the identifier the app sent (ADR-0007) against the session's device, on the
 * server: the identifier is never returned. On DEVICE_MISMATCH the app logs out and wipes
 * its data.
 */
export async function requireBoundDevice(
  devices: UserDeviceRepository,
  principal: AppPrincipal,
  deviceIdentifier: string,
): Promise<UserDevice> {
  const device = await devices.findById(principal.deviceId);
  if (!device || device.deviceIdentifier !== deviceIdentifier) {
    throw new DeviceMismatchError();
  }
  return device;
}
