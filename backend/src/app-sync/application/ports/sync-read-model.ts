import type {
  MembershipRole,
  ScheduleMode,
} from '../../../access/domain/access-policy.js';
import type { ScheduleRule } from '../../../access/domain/schedule.js';
import type { GateType } from '../../../gates/domain/gate.js';

export interface SyncMembership {
  id: string;
  role: MembershipRole;
  suspended: boolean;
  scheduleMode: ScheduleMode;
  scheduleRules: ScheduleRule[];
  unit: { id: string; label: string };
  contract: SyncContract;
}

export interface SyncContract {
  id: string;
  name: string;
  timezone: string;
  /** How many members of each role a unit may have (suspended ones count). */
  maxPrimaryPerUnit: number;
  maxSecondaryPerUnit: number;
  maxEmployeePerUnit: number;
}

export interface SyncGate {
  id: string;
  contractId: string;
  name: string;
  type: GateType;
}

export interface SyncController {
  id: string;
  contractId: string;
  /** As the CMS shows it, e.g. "Lobby principal". */
  name: string;
  bleName: string;
  secretEncrypted: string;
  /** Gates whose actuators this controller is linked to. */
  gateIds: string[];
}

/** Everything the app needs for offline (BLE) opening, read in as few queries as possible. */
export abstract class SyncReadModel {
  /**
   * Memberships not deleted, in active units of active contracts (suspended included),
   * ordered by contract name, then unit label.
   */
  abstract listMemberships(userId: string): Promise<SyncMembership[]>;
  /** Active gates of the contracts, ordered by name. */
  abstract listGates(contractIds: string[]): Promise<SyncGate[]>;
  abstract listControllers(contractIds: string[]): Promise<SyncController[]>;
}
