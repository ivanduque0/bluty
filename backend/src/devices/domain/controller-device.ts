import type { AuditSnapshot } from '../../shared/application/ports/audit-trail.js';

export const CONNECTIVITIES = ['online', 'ble_only'] as const;
/** online: BLE + internet (MQTT, remote opening). ble_only: BLE only. */
export type Connectivity = (typeof CONNECTIVITIES)[number];

export type DeviceStatus = 'online' | 'offline';

/**
 * ESP32 that receives open commands (BLE from the app, MQTT when online) and forwards them
 * to its actuators over the local network. See ADR-0006. Called "ControllerDevice" in code
 * so it can't be confused with HTTP controllers.
 *
 * Its secret (ADR-0004) is not part of this model: it's only read when it must be handed out.
 */
export interface ControllerDevice {
  id: string;
  contractId: string;
  /** Shown in the CMS, e.g. "Lobby". Unique within the contract. */
  name: string;
  description: string | null;
  /** Static IP on the site's local network. */
  ipAddress: string;
  /** Device network it joins (ADR-0014). Null for controllers registered before networks. */
  networkId: string | null;
  /** Name advertised over BLE, generated from the id. */
  bleName: string;
  connectivity: Connectivity;
  /** MQTT thing name, only for online controllers. */
  thingName: string | null;
  /** Reported by the device. */
  firmwareVersion: string | null;
  /** Last known MQTT connection state, from its heartbeats and Last Will (controller-status.ts). */
  status: DeviceStatus;
  lastSeenAt: Date | null;
  /** Wi-Fi signal in dBm from its last heartbeat. */
  rssi: number | null;
  createdAt: Date;
}

/** e.g. "BLUTY-3F2A9C1D4E5B": 48 random bits from the id, short enough for a BLE advert. */
export function bleNameFor(id: string): string {
  return `BLUTY-${id.replaceAll('-', '').slice(0, 12).toUpperCase()}`;
}

export function thingNameFor(
  id: string,
  connectivity: Connectivity,
): string | null {
  return connectivity === 'online' ? `bluty-${id}` : null;
}

/** Never includes the secret. */
export function controllerSnapshot(
  controller: ControllerDevice,
): AuditSnapshot {
  return {
    id: controller.id,
    contractId: controller.contractId,
    name: controller.name,
    description: controller.description,
    ipAddress: controller.ipAddress,
    networkId: controller.networkId,
    bleName: controller.bleName,
    connectivity: controller.connectivity,
    thingName: controller.thingName,
  };
}
