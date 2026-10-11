import { Injectable } from '@nestjs/common';
import type { AppPrincipal } from '../../../app-auth/application/ports/app-access-token-issuer.js';
import { UserDeviceRepository } from '../../../app-auth/application/ports/user-device.repository.js';
import { DeviceMismatchError } from '../../../app-auth/domain/app-auth-errors.js';
import { RestrictionRepository } from '../../../restrictions/application/ports/restriction.repository.js';
import {
  effectiveAccess,
  type EffectiveAccess,
} from '../../../restrictions/domain/effective-access.js';
import { Clock } from '../../../shared/application/ports/clock.js';
import { SecretCipher } from '../../../shared/application/ports/secret-cipher.js';
import {
  BLE_SYNC_VALIDITY_DAYS,
  contractsWithKeys,
} from '../../domain/sync-policy.js';
import {
  SyncReadModel,
  type SyncMembership,
} from '../ports/sync-read-model.js';

export interface SyncedMembership extends SyncMembership {
  /** Contract, unit and member restrictions already combined: the app only checks the schedule. */
  access: EffectiveAccess;
}

export interface SyncedController {
  id: string;
  contractId: string;
  bleName: string;
  /** In plain text, for the BLE challenge–response (ADR-0004). */
  secret: string;
  gateIds: string[];
}

export interface SyncData {
  syncedAt: Date;
  /** The app refuses BLE opens this many days after syncedAt until it syncs again. */
  validityDays: number;
  memberships: SyncedMembership[];
  controllers: SyncedController[];
}

/**
 * What the app needs to open gates over BLE without internet (docs/architecture.md, 4.2).
 * Restrictions are combined here so the rule lives in one place; the schedule is left to
 * the app because it depends on the time of the open.
 *
 * The app sends its device identifier on every sync (ADR-0007). It is compared here, never
 * returned: on a mismatch the app must log out and wipe its data, secrets included.
 */
@Injectable()
export class GetSyncDataUseCase {
  constructor(
    private readonly readModel: SyncReadModel,
    private readonly restrictions: RestrictionRepository,
    private readonly devices: UserDeviceRepository,
    private readonly cipher: SecretCipher,
    private readonly clock: Clock,
  ) {}

  async execute(
    principal: AppPrincipal,
    deviceIdentifier: string,
  ): Promise<SyncData> {
    const device = await this.devices.findById(principal.deviceId);
    if (!device || device.deviceIdentifier !== deviceIdentifier) {
      throw new DeviceMismatchError();
    }

    const memberships = await this.readModel.listMemberships(principal.userId);
    const contractIds = [...new Set(memberships.map((m) => m.contract.id))];
    const withKeys = [...contractsWithKeys(memberships)];

    const [gates, controllers] = await Promise.all([
      this.readModel.listGates(contractIds),
      this.readModel.listControllers(withKeys),
    ]);

    const synced = await Promise.all(
      memberships.map(async (membership) => ({
        ...membership,
        access: effectiveAccess(
          gates.filter((g) => g.contractId === membership.contract.id),
          await this.restrictions.applicableTo({
            contractId: membership.contract.id,
            unitId: membership.unit.id,
            membershipId: membership.id,
          }),
        ),
      })),
    );

    const syncedAt = this.clock.now();
    await this.devices.recordSync(principal.deviceId, syncedAt);

    return {
      syncedAt,
      validityDays: BLE_SYNC_VALIDITY_DAYS,
      memberships: synced,
      controllers: controllers.map(({ secretEncrypted, ...controller }) => ({
        ...controller,
        secret: this.cipher.decrypt(secretEncrypted),
      })),
    };
  }
}
