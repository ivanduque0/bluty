import type { AuditSnapshot } from '../../shared/application/ports/audit-trail.js';

/**
 * A Wi-Fi network of a contract's site that its controllers and actuators join (ADR-0014),
 * e.g. one at the vehicle entrance and one in the building. Each device is anchored to one.
 *
 * Its password is not part of this model: it's encrypted at rest and only read when it must
 * be handed out (provisioning data, or "view password").
 */
export interface DeviceNetwork {
  id: string;
  contractId: string;
  /** Shown in the CMS, e.g. "Building". Unique within the contract. */
  name: string;
  ssid: string;
  netmask: string;
  gateway: string;
  createdAt: Date;
  updatedAt: Date;
}

/** What a device needs to join the network, password included: provisioning only. */
export interface NetworkSettings {
  ssid: string;
  password: string;
  netmask: string;
  gateway: string;
}

/** Never includes the password. */
/**
 * 1 to 32 bytes in UTF-8 (802.11's limit, in bytes, not characters) and no control
 * characters, as the devices' provisioning scripts accept it (ADR-0014).
 */
export function isSsid(ssid: string): boolean {
  const bytes = Buffer.byteLength(ssid, 'utf8');
  // eslint-disable-next-line no-control-regex
  return bytes >= 1 && bytes <= 32 && !/[\u0000-\u001f\u007f]/.test(ssid);
}

export function deviceNetworkSnapshot(network: DeviceNetwork): AuditSnapshot {
  return {
    id: network.id,
    contractId: network.contractId,
    name: network.name,
    ssid: network.ssid,
    netmask: network.netmask,
    gateway: network.gateway,
  };
}
