import { Injectable } from '@nestjs/common';
import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import { ContractRepository } from '../../../contracts/application/ports/contract.repository.js';
import { ContractNotFoundError } from '../../../contracts/domain/contract-errors.js';
import { Clock } from '../../../shared/application/ports/clock.js';
import {
  UnitLabelTakenError,
  UnitNotFoundError,
} from '../../domain/unit-errors.js';
import { unitSnapshot, type Unit } from '../../domain/unit.js';
import { UnitsUnitOfWork } from '../ports/units-unit-of-work.js';
import { UnitRepository } from '../ports/unit.repository.js';

const ENTITY = 'unit';

@Injectable()
export class CreateUnitUseCase {
  constructor(private readonly unitOfWork: UnitsUnitOfWork) {}

  execute(
    actor: CmsPrincipal,
    contractId: string,
    label: string,
  ): Promise<Unit> {
    const trimmed = label.trim();

    return this.unitOfWork.run(async (tx) => {
      if (!(await tx.contracts.findActiveById(contractId))) {
        throw new ContractNotFoundError();
      }
      if (await tx.units.existsActiveLabel(contractId, trimmed)) {
        throw new UnitLabelTakenError();
      }

      const unit = await tx.units.create({ contractId, label: trimmed });
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.create`,
        entityType: ENTITY,
        entityId: unit.id,
        after: unitSnapshot(unit),
      });
      return unit;
    });
  }
}

@Injectable()
export class ListUnitsUseCase {
  constructor(
    private readonly contracts: ContractRepository,
    private readonly units: UnitRepository,
  ) {}

  async execute(contractId: string): Promise<Unit[]> {
    if (!(await this.contracts.findActiveById(contractId))) {
      throw new ContractNotFoundError();
    }
    return this.units.listActiveByContract(contractId);
  }
}

@Injectable()
export class RenameUnitUseCase {
  constructor(private readonly unitOfWork: UnitsUnitOfWork) {}

  execute(
    actor: CmsPrincipal,
    contractId: string,
    unitId: string,
    label: string,
  ): Promise<Unit> {
    const trimmed = label.trim();

    return this.unitOfWork.run(async (tx) => {
      if (!(await tx.contracts.findActiveById(contractId))) {
        throw new ContractNotFoundError();
      }
      const before = await tx.units.findActiveById(contractId, unitId);
      if (!before) throw new UnitNotFoundError();
      if (await tx.units.existsActiveLabel(contractId, trimmed, unitId)) {
        throw new UnitLabelTakenError();
      }

      const after = await tx.units.rename(unitId, trimmed);
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.update`,
        entityType: ENTITY,
        entityId: unitId,
        before: unitSnapshot(before),
        after: unitSnapshot(after),
      });
      return after;
    });
  }
}

/** Soft delete: the unit disappears from the CMS but its history (and members' history) is kept. */
@Injectable()
export class DeleteUnitUseCase {
  constructor(
    private readonly unitOfWork: UnitsUnitOfWork,
    private readonly clock: Clock,
  ) {}

  async execute(
    actor: CmsPrincipal,
    contractId: string,
    unitId: string,
  ): Promise<void> {
    await this.unitOfWork.run(async (tx) => {
      if (!(await tx.contracts.findActiveById(contractId))) {
        throw new ContractNotFoundError();
      }
      const unit = await tx.units.findActiveById(contractId, unitId);
      if (!unit) throw new UnitNotFoundError();

      await tx.units.softDelete(unitId, this.clock.now());
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.delete`,
        entityType: ENTITY,
        entityId: unitId,
        before: unitSnapshot(unit),
      });
    });
  }
}
