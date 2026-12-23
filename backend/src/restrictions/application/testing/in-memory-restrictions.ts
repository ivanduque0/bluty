import { randomUUID } from 'node:crypto';
import type { Restrictions } from '../../../access/domain/access-policy.js';
import { InMemoryGateRepository } from '../../../gates/application/testing/in-memory-gates.js';
import { createMembershipsTestKit } from '../../../memberships/application/testing/in-memory-memberships.js';
import { InMemoryAuditTrail } from '../../../shared/testing/in-memory-audit-trail.js';
import {
  targetId,
  type GateRestriction,
  type RestrictionTarget,
  type Service,
  type ServiceRestriction,
} from '../../domain/restriction.js';
import {
  RestrictionRepository,
  type GateRestrictionWithName,
  type RestrictionAuthor,
} from '../ports/restriction.repository.js';
import {
  RestrictionsUnitOfWork,
  type RestrictionsTransaction,
} from '../ports/restrictions-unit-of-work.js';

/** In-memory adapters for unit-testing restrictions use cases without a database. */

function sameTarget(a: RestrictionTarget, b: RestrictionTarget): boolean {
  return a.scope === b.scope && targetId(a) === targetId(b);
}

export class InMemoryRestrictionRepository extends RestrictionRepository {
  gates: GateRestriction[] = [];
  services: ServiceRestriction[] = [];

  constructor(private readonly gateRepo: InMemoryGateRepository) {
    super();
  }

  listGateRestrictions(
    target: RestrictionTarget,
  ): Promise<GateRestrictionWithName[]> {
    return Promise.resolve(
      this.gates
        .filter((r) => sameTarget(r.target, target))
        .map((r) => ({
          ...r,
          gateName: this.gateRepo.rows.get(r.gateId)!.name,
        }))
        .sort((a, b) => a.gateName.localeCompare(b.gateName)),
    );
  }

  listServiceRestrictions(
    target: RestrictionTarget,
  ): Promise<ServiceRestriction[]> {
    return Promise.resolve(
      this.services.filter((r) => sameTarget(r.target, target)),
    );
  }

  findGateRestriction(
    target: RestrictionTarget,
    gateId: string,
  ): Promise<GateRestriction | null> {
    return Promise.resolve(
      this.gates.find(
        (r) => sameTarget(r.target, target) && r.gateId === gateId,
      ) ?? null,
    );
  }

  findServiceRestriction(
    target: RestrictionTarget,
    service: Service,
  ): Promise<ServiceRestriction | null> {
    return Promise.resolve(
      this.services.find(
        (r) => sameTarget(r.target, target) && r.service === service,
      ) ?? null,
    );
  }

  async addGateRestriction(
    target: RestrictionTarget,
    gateId: string,
    by: RestrictionAuthor,
  ): Promise<GateRestriction> {
    const existing = await this.findGateRestriction(target, gateId);
    if (existing) return existing;
    const created: GateRestriction = {
      id: randomUUID(),
      target,
      gateId,
      createdByType: by.type,
      createdById: by.id,
      createdAt: new Date(),
    };
    this.gates.push(created);
    return created;
  }

  async addServiceRestriction(
    target: RestrictionTarget,
    service: Service,
    by: RestrictionAuthor,
  ): Promise<ServiceRestriction> {
    const existing = await this.findServiceRestriction(target, service);
    if (existing) return existing;
    const created: ServiceRestriction = {
      id: randomUUID(),
      target,
      service,
      createdByType: by.type,
      createdById: by.id,
      createdAt: new Date(),
    };
    this.services.push(created);
    return created;
  }

  removeGateRestriction(id: string): Promise<void> {
    this.gates = this.gates.filter((r) => r.id !== id);
    return Promise.resolve();
  }

  removeServiceRestriction(id: string): Promise<void> {
    this.services = this.services.filter((r) => r.id !== id);
    return Promise.resolve();
  }

  applicableTo(member: {
    contractId: string;
    unitId: string;
    membershipId: string;
  }): Promise<Restrictions> {
    const ids = {
      contract: member.contractId,
      unit: member.unitId,
      membership: member.membershipId,
    };
    const group = <R extends GateRestriction | ServiceRestriction, T>(
      rows: R[],
      valueOf: (row: R) => T,
    ) => ({
      contract: new Set(
        rows
          .filter((r) =>
            sameTarget(r.target, {
              scope: 'contract',
              contractId: ids.contract,
            }),
          )
          .map(valueOf),
      ),
      unit: new Set(
        rows
          .filter((r) =>
            sameTarget(r.target, { scope: 'unit', unitId: ids.unit }),
          )
          .map(valueOf),
      ),
      membership: new Set(
        rows
          .filter((r) =>
            sameTarget(r.target, {
              scope: 'membership',
              membershipId: ids.membership,
            }),
          )
          .map(valueOf),
      ),
    });
    return Promise.resolve({
      gateIds: group(this.gates, (r) => r.gateId),
      services: group(this.services, (r) => r.service),
    });
  }
}

/** Like a database transaction: changes are rolled back if the work throws. */
export class InMemoryRestrictionsUnitOfWork extends RestrictionsUnitOfWork {
  constructor(
    private readonly tx: RestrictionsTransaction & {
      restrictions: InMemoryRestrictionRepository;
      audit: InMemoryAuditTrail;
    },
  ) {
    super();
  }

  async run<T>(work: (tx: RestrictionsTransaction) => Promise<T>): Promise<T> {
    const gates = [...this.tx.restrictions.gates];
    const services = [...this.tx.restrictions.services];
    const audit = [...this.tx.audit.entries];
    try {
      return await work(this.tx);
    } catch (error) {
      this.tx.restrictions.gates = gates;
      this.tx.restrictions.services = services;
      this.tx.audit.entries.splice(0, Infinity, ...audit);
      throw error;
    }
  }
}

/**
 * A contract with a unit, two gates and one member (María), wired with in-memory
 * adapters.
 */
export async function createRestrictionsTestKit() {
  const base = await createMembershipsTestKit();
  const gates = new InMemoryGateRepository(new Map(), base.clock);
  const restrictions = new InMemoryRestrictionRepository(gates);
  const audit = new InMemoryAuditTrail();
  const unitOfWork = new InMemoryRestrictionsUnitOfWork({
    contracts: base.contracts,
    units: base.units,
    gates,
    memberships: base.memberships,
    restrictions,
    audit,
  });

  const main = await gates.create({
    contractId: base.contract.id,
    name: 'Main gate',
    type: 'vehicle',
  });
  const pedestrian = await gates.create({
    contractId: base.contract.id,
    name: 'Pedestrian door',
    type: 'pedestrian',
  });
  const user = await base.users.create({
    fullName: 'María Gómez',
    phone: '+584121234567',
    email: null,
  });
  const member = await base.memberships.create({
    unitId: base.unit.id,
    userId: user.id,
    role: 'employee',
    scheduleMode: 'always',
    scheduleRules: [],
    createdByType: 'cms_user',
    createdById: 'staff-1',
  });

  return {
    ...base,
    gates,
    restrictions,
    audit,
    unitOfWork,
    gate: { main, pedestrian },
    member,
    paths: {
      contract: { contractId: base.contract.id },
      unit: { contractId: base.contract.id, unitId: base.unit.id },
      member: {
        contractId: base.contract.id,
        unitId: base.unit.id,
        membershipId: member.id,
      },
    },
  };
}

export type RestrictionsTestKit = Awaited<
  ReturnType<typeof createRestrictionsTestKit>
>;
