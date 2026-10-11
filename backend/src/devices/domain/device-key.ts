import { randomBytes } from 'node:crypto';

/**
 * 256-bit random key as base64url (43 characters): controller secrets for the BLE
 * challenge–response (ADR-0004) and controller–actuator keys (ADR-0006).
 */
export function newDeviceKey(): string {
  return randomBytes(32).toString('base64url');
}
