import type { Restrictions } from '../../../access/domain/access-policy.js';
import { InMemoryUserDeviceRepository } from '../../../app-auth/application/testing/in-memory-app-auth.js';
import { RestrictionRepository } from '../../../restrictions/application/ports/restriction.repository.js';
import { FakeSecretCipher } from '../../../shared/testing/fake-secret-cipher.js';
import { FixedClock } from '../../../shared/testing/fixed-clock.js';
import {
  SyncReadModel,
  type SyncController,
  type SyncGate,
  type SyncMembership,
} from '../ports/sync-read-model.js';
import { GetSyncDataUseCase } from '../use-cases/get-sync-data.use-case.js';

/** In-memory adapters for unit-testing the sync use case without a database. */

export class InMemorySyncReadModel extends SyncReadModel {
  memberships: SyncMembership[] = [];
  gates: SyncGate[] = [];
  controllers: SyncController[] = [];

  listMemberships(): Promise<SyncMembership[]> {
    return Promise.resolve(this.memberships);
  }

  listGates(contractIds: string[]): Promise<SyncGate[]> {
    return Promise.resolve(
      this.gates.filter((g) => contractIds.includes(g.contractId)),
    );
  }

  listControllers(contractIds: string[]): Promise<SyncController[]> {
    return Promise.resolve(
      this.controllers.filter((c) => contractIds.includes(c.contractId)),
    );
  }
}

const none = () => ({
  contract: new Set<never>(),
  unit: new Set<never>(),
  membership: new Set<never>(),
});

/** Only answers applicableTo: restrictions per membership id, none by default. */
export class StubRestrictionRepository extends RestrictionRepository {
  readonly byMembership = new Map<string, Restrictions>();

  applicableTo(member: { membershipId: string }): Promise<Restrictions> {
    return Promise.resolve(
      this.byMembership.get(member.membershipId) ?? {
        gateIds: none(),
        services: none(),
      },
    );
  }

  listGateRestrictions = notUsed;
  listServiceRestrictions = notUsed;
  findGateRestriction = notUsed;
  findServiceRestriction = notUsed;
  addGateRestriction = notUsed;
  addServiceRestriction = notUsed;
  removeGateRestriction = notUsed;
  removeServiceRestriction = notUsed;
}

function notUsed(): never {
  throw new Error('Not used by the sync tests');
}

export function createSyncTestKit() {
  const clock = new FixedClock();
  const readModel = new InMemorySyncReadModel();
  const restrictions = new StubRestrictionRepository();
  const devices = new InMemoryUserDeviceRepository(clock);
  const cipher = new FakeSecretCipher();
  const sync = new GetSyncDataUseCase(
    readModel,
    restrictions,
    devices,
    cipher,
    clock,
  );
  return { clock, readModel, restrictions, devices, cipher, sync };
}
