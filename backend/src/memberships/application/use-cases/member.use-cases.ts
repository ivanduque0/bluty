import { Injectable } from '@nestjs/common';
import type { ScheduleRule } from '../../../access/domain/schedule.js';
import { ContractRepository } from '../../../contracts/application/ports/contract.repository.js';
import { ContractNotFoundError } from '../../../contracts/domain/contract-errors.js';
import type { Contract } from '../../../contracts/domain/contract.js';
import type { Actor } from '../../../shared/application/actor.js';
import { Clock } from '../../../shared/application/ports/clock.js';
import { normalizePhone } from '../../../shared/domain/phone.js';
import { normalizeEmail } from '../../../shared/domain/email.js';
import { UnitRepository } from '../../../units/application/ports/unit.repository.js';
import { UnitNotFoundError } from '../../../units/domain/unit-errors.js';
import type { Unit } from '../../../units/domain/unit.js';
import {
  assertMayAssignRole,
  assertMayManage,
  assertMayUndo,
} from '../../domain/member-permissions.js';
import {
  AppUserEmailTakenError,
  FullNameRequiredError,
  InvalidPhoneError,
  InvalidScheduleError,
  MemberAlreadyInUnitError,
  MemberLimitExceededError,
  MembershipAlreadySuspendedError,
  MembershipNotFoundError,
  MembershipNotSuspendedError,
} from '../../domain/membership-errors.js';
import {
  memberLimitFor,
  membershipSnapshot,
  type AppUser,
  type Membership,
  type MembershipRole,
  type MembershipWithUser,
  type ScheduleMode,
} from '../../domain/membership.js';
import {
  windowsToRules,
  type ScheduleWindow,
} from '../../domain/schedule-window.js';
import {
  MembershipsUnitOfWork,
  type MembershipsTransaction,
} from '../ports/memberships-unit-of-work.js';
import { AppUserRepository } from '../ports/app-user.repository.js';
import { MembershipRepository } from '../ports/membership.repository.js';
import { assertActsForUnit } from '../member-authorization.js';

const ENTITY = 'membership';

export interface AddMemberCommand {
  /** Required only when no app user has the phone yet; existing users keep their name. */
  fullName?: string | null;
  phone: string;
  email?: string | null;
  role: MembershipRole;
  /** Omitted or empty: access at any time. */
  schedule?: ScheduleWindow[] | null;
}

export interface UpdateMemberCommand {
  role?: MembershipRole;
  /** Omitted: keep the current schedule. Null or empty: access at any time. */
  schedule?: ScheduleWindow[] | null;
}

interface ResolvedAccess {
  scheduleMode: ScheduleMode;
  scheduleRules: ScheduleRule[];
}

/**
 * Members have access at any time unless a schedule is given. Primary members always
 * have access, so a schedule for them is rejected rather than silently ignored.
 */
function resolveAccess(
  role: MembershipRole,
  schedule: ScheduleWindow[] | null | undefined,
): ResolvedAccess {
  const windows = schedule ?? [];
  if (role === 'primary') {
    if (windows.length > 0) {
      throw new InvalidScheduleError(
        'Primary members always have access; a schedule cannot be set',
      );
    }
    return { scheduleMode: 'always', scheduleRules: [] };
  }
  if (windows.length === 0)
    return { scheduleMode: 'always', scheduleRules: [] };

  const result = windowsToRules(windows);
  if ('error' in result) throw new InvalidScheduleError(result.error);
  return { scheduleMode: 'scheduled', scheduleRules: result.rules };
}

/**
 * On update: an explicit schedule replaces the current one; a primary member never has one;
 * otherwise the current schedule is kept (also when changing between secondary and employee).
 */
function resolveUpdatedAccess(
  before: Membership,
  role: MembershipRole,
  schedule: ScheduleWindow[] | null | undefined,
): ResolvedAccess {
  if (schedule !== undefined) return resolveAccess(role, schedule);
  if (role === 'primary') return { scheduleMode: 'always', scheduleRules: [] };
  return {
    scheduleMode: before.scheduleMode,
    scheduleRules: before.scheduleRules,
  };
}

async function findUnitInActiveContract(
  tx: Pick<MembershipsTransaction, 'contracts' | 'units'>,
  contractId: string,
  unitId: string,
): Promise<{ contract: Contract; unit: Unit }> {
  const contract = await tx.contracts.findActiveById(contractId);
  if (!contract) throw new ContractNotFoundError();
  const unit = await tx.units.findActiveById(contractId, unitId);
  if (!unit) throw new UnitNotFoundError();
  return { contract, unit };
}

/** Call with the unit locked, so concurrent requests can't both pass the check. */
async function assertRoomFor(
  tx: MembershipsTransaction,
  contract: Contract,
  unit: Unit,
  role: MembershipRole,
): Promise<void> {
  const limit = memberLimitFor(role, contract);
  const current = await tx.memberships.countActiveByRole(unit.id, role);
  if (current >= limit) {
    throw new MemberLimitExceededError(unit.label, role, current, limit);
  }
}

/** Finds a membership the actor may manage (any for CMS users; see member-permissions). */
async function findManageableMembership(
  tx: MembershipsTransaction,
  actor: Actor,
  contractId: string,
  unitId: string,
  membershipId: string,
): Promise<Membership> {
  await findUnitInActiveContract(tx, contractId, unitId);
  await assertActsForUnit(tx.memberships, actor, unitId);
  const membership = await tx.memberships.findActive(unitId, membershipId);
  if (!membership) throw new MembershipNotFoundError();
  assertMayManage(actor, membership);
  return membership;
}

/**
 * Adds a person to a unit. If an app user already has the phone, that account is reused
 * as is (e.g. an employee working in several units); otherwise one is created.
 */
@Injectable()
export class AddMemberUseCase {
  constructor(private readonly unitOfWork: MembershipsUnitOfWork) {}

  async execute(
    actor: Actor,
    contractId: string,
    unitId: string,
    command: AddMemberCommand,
  ): Promise<MembershipWithUser> {
    const phone = normalizePhone(command.phone);
    if (!phone) throw new InvalidPhoneError(command.phone);
    const email = command.email ? normalizeEmail(command.email) : null;
    assertMayAssignRole(actor, command.role);
    const access = resolveAccess(command.role, command.schedule);

    return this.unitOfWork.run(async (tx) => {
      const { contract, unit } = await findUnitInActiveContract(
        tx,
        contractId,
        unitId,
      );
      await assertActsForUnit(tx.memberships, actor, unit.id);
      await tx.unitLock.lock(unit.id);

      let user = await tx.users.findByPhone(phone);
      if (!user) {
        const fullName = command.fullName?.trim();
        if (!fullName) throw new FullNameRequiredError();
        if (email && (await tx.users.existsByEmail(email))) {
          throw new AppUserEmailTakenError();
        }
        user = await tx.users.create({ fullName, phone, email });
      } else if (await tx.memberships.existsActiveForUser(unit.id, user.id)) {
        throw new MemberAlreadyInUnitError();
      }

      await assertRoomFor(tx, contract, unit, command.role);

      const membership = await tx.memberships.create({
        unitId: unit.id,
        userId: user.id,
        role: command.role,
        ...access,
        createdByType: actor.type,
        createdById: actor.id,
      });
      await tx.audit.record({
        actorType: actor.type,
        actorId: actor.id,
        action: `${ENTITY}.create`,
        entityType: ENTITY,
        entityId: membership.id,
        after: { ...membershipSnapshot(membership), phone: user.phone },
      });
      return membership;
    });
  }
}

@Injectable()
export class ListMembersUseCase {
  constructor(
    private readonly contracts: ContractRepository,
    private readonly units: UnitRepository,
    private readonly memberships: MembershipRepository,
  ) {}

  async execute(
    contractId: string,
    unitId: string,
  ): Promise<MembershipWithUser[]> {
    await findUnitInActiveContract(
      { contracts: this.contracts, units: this.units },
      contractId,
      unitId,
    );
    return this.memberships.listActiveByUnit(unitId);
  }
}

/** Changes a member's role and/or schedule. A new role must fit within its limit. */
@Injectable()
export class UpdateMemberUseCase {
  constructor(private readonly unitOfWork: MembershipsUnitOfWork) {}

  async execute(
    actor: Actor,
    contractId: string,
    unitId: string,
    membershipId: string,
    command: UpdateMemberCommand,
  ): Promise<MembershipWithUser> {
    return this.unitOfWork.run(async (tx) => {
      const { contract, unit } = await findUnitInActiveContract(
        tx,
        contractId,
        unitId,
      );
      await assertActsForUnit(tx.memberships, actor, unit.id);
      await tx.unitLock.lock(unit.id);
      const before = await tx.memberships.findActive(unit.id, membershipId);
      if (!before) throw new MembershipNotFoundError();
      assertMayManage(actor, before);

      const role = command.role ?? before.role;
      assertMayAssignRole(actor, role);
      const roleChanged = role !== before.role;
      const access = resolveUpdatedAccess(before, role, command.schedule);

      if (roleChanged) await assertRoomFor(tx, contract, unit, role);

      const after = await tx.memberships.updateAccess(membershipId, {
        role,
        ...access,
      });
      await tx.audit.record({
        actorType: actor.type,
        actorId: actor.id,
        action: `${ENTITY}.update`,
        entityType: ENTITY,
        entityId: membershipId,
        before: membershipSnapshot(before),
        after: membershipSnapshot(after),
      });
      return after;
    });
  }
}

/** Suspended members can't open gates but keep their slot in the unit's limit. */
@Injectable()
export class SuspendMemberUseCase {
  constructor(
    private readonly unitOfWork: MembershipsUnitOfWork,
    private readonly clock: Clock,
  ) {}

  async execute(
    actor: Actor,
    contractId: string,
    unitId: string,
    membershipId: string,
  ): Promise<MembershipWithUser> {
    return this.unitOfWork.run(async (tx) => {
      const before = await findManageableMembership(
        tx,
        actor,
        contractId,
        unitId,
        membershipId,
      );
      if (before.suspendedAt) throw new MembershipAlreadySuspendedError();

      const after = await tx.memberships.suspend(
        membershipId,
        this.clock.now(),
        actor,
      );
      await tx.audit.record({
        actorType: actor.type,
        actorId: actor.id,
        action: `${ENTITY}.suspend`,
        entityType: ENTITY,
        entityId: membershipId,
        before: membershipSnapshot(before),
        after: membershipSnapshot(after),
      });
      return after;
    });
  }
}

/** Suspended members already hold their slot, so reactivating never exceeds a limit. */
@Injectable()
export class ReactivateMemberUseCase {
  constructor(private readonly unitOfWork: MembershipsUnitOfWork) {}

  async execute(
    actor: Actor,
    contractId: string,
    unitId: string,
    membershipId: string,
  ): Promise<MembershipWithUser> {
    return this.unitOfWork.run(async (tx) => {
      const before = await findManageableMembership(
        tx,
        actor,
        contractId,
        unitId,
        membershipId,
      );
      if (!before.suspendedAt) throw new MembershipNotSuspendedError();
      assertMayUndo(actor, before.suspendedByType);

      const after = await tx.memberships.reactivate(membershipId);
      await tx.audit.record({
        actorType: actor.type,
        actorId: actor.id,
        action: `${ENTITY}.reactivate`,
        entityType: ENTITY,
        entityId: membershipId,
        before: membershipSnapshot(before),
        after: membershipSnapshot(after),
      });
      return after;
    });
  }
}

/** Soft delete: the member loses access and frees the slot; their history is kept. */
@Injectable()
export class RemoveMemberUseCase {
  constructor(
    private readonly unitOfWork: MembershipsUnitOfWork,
    private readonly clock: Clock,
  ) {}

  async execute(
    actor: Actor,
    contractId: string,
    unitId: string,
    membershipId: string,
  ): Promise<void> {
    await this.unitOfWork.run(async (tx) => {
      const membership = await findManageableMembership(
        tx,
        actor,
        contractId,
        unitId,
        membershipId,
      );

      await tx.memberships.softDelete(membershipId, this.clock.now());
      await tx.audit.record({
        actorType: actor.type,
        actorId: actor.id,
        action: `${ENTITY}.delete`,
        entityType: ENTITY,
        entityId: membershipId,
        before: membershipSnapshot(membership),
      });
    });
  }
}

export interface PhoneLookup {
  /** The number as it will be stored (E.164). */
  phone: string;
  /** The account with this phone, if any. It is reused as is when adding the member. */
  user: AppUser | null;
  /** The person is already a member of this unit. */
  alreadyInUnit: boolean;
}

/**
 * First step of adding a member: tells whether the phone already has an account (so its
 * name is shown instead of asked for) and whether that person is already in the unit.
 */
@Injectable()
export class LookupMemberPhoneUseCase {
  constructor(
    private readonly contracts: ContractRepository,
    private readonly units: UnitRepository,
    private readonly users: AppUserRepository,
    private readonly memberships: MembershipRepository,
  ) {}

  async execute(
    actor: Actor,
    contractId: string,
    unitId: string,
    rawPhone: string,
  ): Promise<PhoneLookup> {
    const phone = normalizePhone(rawPhone);
    if (!phone) throw new InvalidPhoneError(rawPhone);
    await findUnitInActiveContract(
      { contracts: this.contracts, units: this.units },
      contractId,
      unitId,
    );
    await assertActsForUnit(this.memberships, actor, unitId);

    const user = await this.users.findByPhone(phone);
    const alreadyInUnit = user
      ? await this.memberships.existsActiveForUser(unitId, user.id)
      : false;
    return { phone, user, alreadyInUnit };
  }
}
