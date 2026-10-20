import { ApiProperty } from '@nestjs/swagger';
import type {
  MembershipRole,
  ScheduleMode,
} from '../../../access/domain/access-policy.js';
import { ScheduleWindowDto } from '../../../memberships/http/dto/member.dto.js';
import { rulesToWindows } from '../../../memberships/domain/schedule-window.js';
import { EffectiveAccessDto } from '../../../restrictions/http/dto/restriction.dto.js';
import type {
  SyncData,
  SyncedMembership,
} from '../../application/use-cases/get-sync-data.use-case.js';

export class SyncUnitDto {
  /** @example "9b2c4d6e-8f0a-4b1c-9d3e-5f7a9b1c3d5e" */
  id: string;

  /** @example "Apt 4B" */
  label: string;
}

export class SyncContractDto {
  /** @example "c3a1e2f4-5b6d-4e7f-8a9b-0c1d2e3f4a5b" */
  id: string;

  /** @example "Torres del Parque" */
  name: string;

  /**
   * IANA time zone in which the schedule is evaluated.
   * @example "America/Caracas"
   */
  timezone: string;

  /**
   * How many primary members a unit may have. Suspended members count; a removed one
   * frees the slot.
   * @example 2
   */
  maxPrimaryPerUnit: number;

  /**
   * How many secondary members a unit may have (shown to primaries when adding one).
   * @example 4
   */
  maxSecondaryPerUnit: number;

  /**
   * How many employees a unit may have.
   * @example 3
   */
  maxEmployeePerUnit: number;
}

export class SyncMembershipDto {
  /** @example "1d3f5b7a-9c2e-4d6f-8a1b-3c5e7f9a2b4d" */
  id: string;

  @ApiProperty({ enum: ['primary', 'secondary', 'employee'] })
  role: MembershipRole;

  /** The app shows that access is suspended when the member tries to open. */
  suspended: boolean;

  unit: SyncUnitDto;

  contract: SyncContractDto;

  /** "always": no time limit. "scheduled": only within `schedule`. */
  @ApiProperty({ enum: ['always', 'scheduled'] })
  scheduleMode: ScheduleMode;

  /** Weekly windows in the contract's time zone. Evaluated by the app at the time of the open. */
  @ApiProperty({ type: [ScheduleWindowDto] })
  schedule: ScheduleWindowDto[];

  /** Gates and services after combining contract, unit and member restrictions. */
  access: EffectiveAccessDto;

  static from(membership: SyncedMembership): SyncMembershipDto {
    return {
      id: membership.id,
      role: membership.role,
      suspended: membership.suspended,
      unit: membership.unit,
      contract: membership.contract,
      scheduleMode: membership.scheduleMode,
      schedule: rulesToWindows(membership.scheduleRules),
      access: EffectiveAccessDto.from(membership.access),
    };
  }
}

export class SyncControllerDto {
  /** @example "3f2a9c1d-4e5b-4c6d-8e7f-9a0b1c2d3e4f" */
  id: string;

  /** @example "c3a1e2f4-5b6d-4e7f-8a9b-0c1d2e3f4a5b" */
  contractId: string;

  /**
   * As the CMS shows it: the app titles the gates found nearby with it.
   * @example "Lobby principal"
   */
  name: string;

  /**
   * Name to look for when scanning BLE.
   * @example "BLUTY-3F2A9C1D4E5B"
   */
  bleName: string;

  /**
   * Key for the BLE challenge–response (ADR-0004). Store it in secure storage (Keychain /
   * Keystore) and wipe it on logout or DEVICE_MISMATCH.
   * @example "q9Vf0r3T1wX5yZb8cD2eF4gH6iJ7kL0mN1oP3qR5sT8"
   */
  secret: string;

  /** Gates this controller can open. */
  gateIds: string[];
}

/**
 * Everything needed to open gates over BLE without internet (docs/architecture.md, 4.2).
 * Controllers are only included for buildings where the user has a membership that isn't
 * suspended.
 */
export class SyncResponseDto {
  syncedAt: Date;

  /**
   * BLE opens are refused this many days after `syncedAt` until the app syncs again.
   * @example 7
   */
  validityDays: number;

  /** Ordered by building name, then unit label. */
  @ApiProperty({ type: [SyncMembershipDto] })
  memberships: SyncMembershipDto[];

  @ApiProperty({ type: [SyncControllerDto] })
  controllers: SyncControllerDto[];

  static from(data: SyncData): SyncResponseDto {
    return {
      syncedAt: data.syncedAt,
      validityDays: data.validityDays,
      memberships: data.memberships.map(SyncMembershipDto.from),
      controllers: data.controllers,
    };
  }
}
