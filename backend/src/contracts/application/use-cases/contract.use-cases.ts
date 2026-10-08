import { Injectable } from '@nestjs/common';
import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import { Clock } from '../../../shared/application/ports/clock.js';
import {
  ContractNotFoundError,
  InvalidTimeZoneError,
} from '../../domain/contract-errors.js';
import {
  contractSnapshot,
  DEFAULT_MEMBER_LIMITS,
  isValidTimeZone,
  type Contract,
  type MemberLimits,
} from '../../domain/contract.js';
import {
  ContractRepository,
  type ContractChanges,
} from '../ports/contract.repository.js';
import { ContractsUnitOfWork } from '../ports/contracts-unit-of-work.js';

export interface CreateContractCommand extends Partial<MemberLimits> {
  name: string;
  address?: string | null;
  timezone: string;
}

export type UpdateContractCommand = Partial<CreateContractCommand>;

const ENTITY = 'contract';

function assertTimeZone(timeZone: string | undefined): void {
  if (timeZone !== undefined && !isValidTimeZone(timeZone)) {
    throw new InvalidTimeZoneError(timeZone);
  }
}

@Injectable()
export class CreateContractUseCase {
  constructor(private readonly unitOfWork: ContractsUnitOfWork) {}

  async execute(
    actor: CmsPrincipal,
    command: CreateContractCommand,
  ): Promise<Contract> {
    assertTimeZone(command.timezone);

    return this.unitOfWork.run(async (tx) => {
      const contract = await tx.contracts.create({
        name: command.name.trim(),
        address: command.address?.trim() || null,
        timezone: command.timezone,
        maxPrimaryPerUnit:
          command.maxPrimaryPerUnit ?? DEFAULT_MEMBER_LIMITS.maxPrimaryPerUnit,
        maxSecondaryPerUnit:
          command.maxSecondaryPerUnit ??
          DEFAULT_MEMBER_LIMITS.maxSecondaryPerUnit,
        maxEmployeePerUnit:
          command.maxEmployeePerUnit ??
          DEFAULT_MEMBER_LIMITS.maxEmployeePerUnit,
      });
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.create`,
        entityType: ENTITY,
        entityId: contract.id,
        after: contractSnapshot(contract),
      });
      return contract;
    });
  }
}

@Injectable()
export class ListContractsUseCase {
  constructor(private readonly contracts: ContractRepository) {}

  execute(): Promise<Contract[]> {
    return this.contracts.listActive();
  }
}

@Injectable()
export class GetContractUseCase {
  constructor(private readonly contracts: ContractRepository) {}

  async execute(id: string): Promise<Contract> {
    const contract = await this.contracts.findActiveById(id);
    if (!contract) throw new ContractNotFoundError();
    return contract;
  }
}

/**
 * Lowering a member limit never removes existing members: it only blocks adding new
 * ones of that role while the unit is at or above the limit (architecture, 3.2).
 */
@Injectable()
export class UpdateContractUseCase {
  constructor(private readonly unitOfWork: ContractsUnitOfWork) {}

  async execute(
    actor: CmsPrincipal,
    id: string,
    command: UpdateContractCommand,
  ): Promise<Contract> {
    assertTimeZone(command.timezone);
    const changes: ContractChanges = {
      ...command,
      ...(command.name !== undefined && { name: command.name.trim() }),
      ...(command.address !== undefined && {
        address: command.address?.trim() || null,
      }),
    };

    return this.unitOfWork.run(async (tx) => {
      const before = await tx.contracts.findActiveById(id);
      if (!before) throw new ContractNotFoundError();

      const after = await tx.contracts.update(id, changes);
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.update`,
        entityType: ENTITY,
        entityId: id,
        before: contractSnapshot(before),
        after: contractSnapshot(after),
      });
      return after;
    });
  }
}

/**
 * Soft-deletes the contract. Its units and gates are left as they are: every unit and
 * gate operation checks that the contract is active, so they become inaccessible too.
 */
@Injectable()
export class DeleteContractUseCase {
  constructor(
    private readonly unitOfWork: ContractsUnitOfWork,
    private readonly clock: Clock,
  ) {}

  async execute(actor: CmsPrincipal, id: string): Promise<void> {
    const now = this.clock.now();

    await this.unitOfWork.run(async (tx) => {
      const contract = await tx.contracts.findActiveById(id);
      if (!contract) throw new ContractNotFoundError();

      await tx.contracts.softDelete(id, now);
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.delete`,
        entityType: ENTITY,
        entityId: id,
        before: contractSnapshot(contract),
      });
    });
  }
}
