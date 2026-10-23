import type { AuditSnapshot } from '../../shared/application/ports/audit-trail.js';

/** ESP-01 with a relay that opens one gate. A gate has at most one actuator. See ADR-0006. */
export interface Actuator {
  id: string;
  /** Always the gate's contract (enforced by the foreign key). */
  contractId: string;
  gateId: string;
  /** Static IP on the site's local network. */
  ipAddress: string;
  /** Device network it joins (ADR-0014). Null for actuators registered before networks. */
  networkId: string | null;
  /** Reported by the device. */
  firmwareVersion: string | null;
  createdAt: Date;
}

export function actuatorSnapshot(actuator: Actuator): AuditSnapshot {
  return {
    id: actuator.id,
    contractId: actuator.contractId,
    gateId: actuator.gateId,
    ipAddress: actuator.ipAddress,
    networkId: actuator.networkId,
  };
}
