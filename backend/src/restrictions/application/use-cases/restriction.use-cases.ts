import { Injectable } from '@nestjs/common';
import { ContractRepository } from '../../../contracts/application/ports/contract.repository.js';
import { ContractNotFoundError } from '../../../contracts/domain/contract-errors.js';
import { GateRepository } from '../../../gates/application/ports/gate.repository.js';
import { GateNotFoundError } from '../../../gates/domain/gate-errors.js';
import { assertActsForUnit } from '../../../memberships/application/member-authorization.js';
import { MembershipRepository } from '../../../memberships/application/ports/membership.repository.js';
import {
  assertMayManage,
  assertMayUndo,
} from '../../../memberships/domain/member-permissions.js';
import { MembershipNotFoundError } from '../../../memberships/domain/membership-errors.js';
import type { Actor } from '../../../shared/application/actor.js';
import { UnitRepository } from '../../../units/application/ports/unit.repository.js';
import { UnitNotFoundError } from '../../../units/domain/unit-errors.js';
import {
  effectiveAccess,
  type EffectiveAccess,
} from '../../domain/effective-access.js';
import {
  CmsOnlyRestrictionLevelError,
  RestrictionNotFoundError,
} from '../../domain/restriction-errors.js';
import {
  restrictionSnapshot,
  type GateRestriction,
  type RestrictionTarget,
  type Service,
  type ServiceRestriction,
} from '../../domain/restriction.js';
import {
  RestrictionRepository,
  type GateRestrictionWithName,
} from '../ports/restriction.repository.js';
import {
  RestrictionsUnitOfWork,
  type RestrictionsTransaction,
} from '../ports/restrictions-unit-of-work.js';

/** Where in the hierarchy a restriction is set: unit and member are optional. */
export interface TargetPath {
  contractId: string;
  unitId?: string;
  membershipId?: string;
}

type TargetLookups = Pick<
  RestrictionsTransaction,
  'contracts' | 'units' | 'memberships'
>;

/**
 * Checks every level of the path exists and is active, and returns the target. With an
 * actor, also checks they may restrict it: primary members only restrict secondary members
 * and employees of their own unit (docs/architecture.md, section 4.4).
 */
async function resolveTarget(
  repos: TargetLookups,
  path: TargetPath,
  actor?: Actor,
): Promise<RestrictionTarget> {
  if (!(await repos.contracts.findActiveById(path.contractId))) {
    throw new ContractNotFoundError();
  }
  const memberLevel = path.unitId && path.membershipId;
  if (actor?.type === 'member' && !memberLevel) {
    throw new CmsOnlyRestrictionLevelError();
  }
  if (!path.unitId) return { scope: 'contract', contractId: path.contractId };

  if (!(await repos.units.findActiveById(path.contractId, path.unitId))) {
    throw new UnitNotFoundError();
  }
  if (!path.membershipId) return { scope: 'unit', unitId: path.unitId };

  if (actor) await assertActsForUnit(repos.memberships, actor, path.unitId);
  const membership = await repos.memberships.findActive(
    path.unitId,
    path.membershipId,
  );
  if (!membership) throw new MembershipNotFoundError();
  if (actor) assertMayManage(actor, membership);
  return { scope: 'membership', membershipId: path.membershipId };
}

/** Restricting something already restricted at that level changes nothing (idempotent). */
@Injectable()
export class RestrictGateUseCase {
  constructor(private readonly unitOfWork: RestrictionsUnitOfWork) {}

  async execute(
    actor: Actor,
    path: TargetPath,
    gateId: string,
  ): Promise<GateRestriction> {
    return this.unitOfWork.run(async (tx) => {
      const target = await resolveTarget(tx, path, actor);
      if (!(await tx.gates.findActiveById(path.contractId, gateId))) {
        throw new GateNotFoundError();
      }
      const existing = await tx.restrictions.findGateRestriction(
        target,
        gateId,
      );
      if (existing) return existing;

      const restriction = await tx.restrictions.addGateRestriction(
        target,
        gateId,
        actor,
      );
      await tx.audit.record({
        actorType: actor.type,
        actorId: actor.id,
        action: 'gate_restriction.create',
        entityType: 'gate_restriction',
        entityId: restriction.id,
        after: restrictionSnapshot(restriction),
      });
      return restriction;
    });
  }
}

@Injectable()
export class LiftGateRestrictionUseCase {
  constructor(private readonly unitOfWork: RestrictionsUnitOfWork) {}

  async execute(actor: Actor, path: TargetPath, gateId: string): Promise<void> {
    await this.unitOfWork.run(async (tx) => {
      const target = await resolveTarget(tx, path, actor);
      const restriction = await tx.restrictions.findGateRestriction(
        target,
        gateId,
      );
      if (!restriction) throw new RestrictionNotFoundError();
      assertMayUndo(actor, restriction.createdByType);

      await tx.restrictions.removeGateRestriction(restriction.id);
      await tx.audit.record({
        actorType: actor.type,
        actorId: actor.id,
        action: 'gate_restriction.delete',
        entityType: 'gate_restriction',
        entityId: restriction.id,
        before: restrictionSnapshot(restriction),
      });
    });
  }
}

/** Restricting something already restricted at that level changes nothing (idempotent). */
@Injectable()
export class RestrictServiceUseCase {
  constructor(private readonly unitOfWork: RestrictionsUnitOfWork) {}

  async execute(
    actor: Actor,
    path: TargetPath,
    service: Service,
  ): Promise<ServiceRestriction> {
    return this.unitOfWork.run(async (tx) => {
      const target = await resolveTarget(tx, path, actor);
      const existing = await tx.restrictions.findServiceRestriction(
        target,
        service,
      );
      if (existing) return existing;

      const restriction = await tx.restrictions.addServiceRestriction(
        target,
        service,
        actor,
      );
      await tx.audit.record({
        actorType: actor.type,
        actorId: actor.id,
        action: 'service_restriction.create',
        entityType: 'service_restriction',
        entityId: restriction.id,
        after: restrictionSnapshot(restriction),
      });
      return restriction;
    });
  }
}

@Injectable()
export class LiftServiceRestrictionUseCase {
  constructor(private readonly unitOfWork: RestrictionsUnitOfWork) {}

  async execute(
    actor: Actor,
    path: TargetPath,
    service: Service,
  ): Promise<void> {
    await this.unitOfWork.run(async (tx) => {
      const target = await resolveTarget(tx, path, actor);
      const restriction = await tx.restrictions.findServiceRestriction(
        target,
        service,
      );
      if (!restriction) throw new RestrictionNotFoundError();
      assertMayUndo(actor, restriction.createdByType);

      await tx.restrictions.removeServiceRestriction(restriction.id);
      await tx.audit.record({
        actorType: actor.type,
        actorId: actor.id,
        action: 'service_restriction.delete',
        entityType: 'service_restriction',
        entityId: restriction.id,
        before: restrictionSnapshot(restriction),
      });
    });
  }
}

export interface RestrictionsAtLevel {
  gates: GateRestrictionWithName[];
  services: ServiceRestriction[];
}

/** Restrictions set at exactly this level (not the inherited ones). */
@Injectable()
export class ListRestrictionsUseCase {
  constructor(
    private readonly contracts: ContractRepository,
    private readonly units: UnitRepository,
    private readonly memberships: MembershipRepository,
    private readonly restrictions: RestrictionRepository,
  ) {}

  private lookups() {
    return {
      contracts: this.contracts,
      units: this.units,
      memberships: this.memberships,
    };
  }

  /** With an actor, only what they may manage (see resolveTarget). */
  async execute(path: TargetPath, actor?: Actor): Promise<RestrictionsAtLevel> {
    const target = await resolveTarget(this.lookups(), path, actor);
    const [gates, services] = await Promise.all([
      this.restrictions.listGateRestrictions(target),
      this.restrictions.listServiceRestrictions(target),
    ]);
    return { gates, services };
  }
}

/**
 * What a member can actually use after combining the three levels, and which level
 * blocks each item: the answer to "why can't I open?".
 */
@Injectable()
export class GetMemberAccessUseCase {
  constructor(
    private readonly contracts: ContractRepository,
    private readonly units: UnitRepository,
    private readonly memberships: MembershipRepository,
    private readonly gates: GateRepository,
    private readonly restrictions: RestrictionRepository,
  ) {}

  private lookups() {
    return {
      contracts: this.contracts,
      units: this.units,
      memberships: this.memberships,
    };
  }

  async execute(path: Required<TargetPath>): Promise<EffectiveAccess> {
    await resolveTarget(this.lookups(), path);
    const [gates, restrictions] = await Promise.all([
      this.gates.listActiveByContract(path.contractId),
      this.restrictions.applicableTo(path),
    ]);
    return effectiveAccess(gates, restrictions);
  }
}
