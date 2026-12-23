import { Injectable } from '@nestjs/common';
import type { CmsPrincipal } from '../../../cms-auth/application/ports/access-token-issuer.js';
import { ContractRepository } from '../../../contracts/application/ports/contract.repository.js';
import { ContractNotFoundError } from '../../../contracts/domain/contract-errors.js';
import { Clock } from '../../../shared/application/ports/clock.js';
import {
  GateHasActuatorError,
  GateNameTakenError,
  GateNotFoundError,
} from '../../domain/gate-errors.js';
import {
  DEFAULT_GATE_TYPE,
  gateSnapshot,
  type Gate,
  type GateType,
} from '../../domain/gate.js';
import { GatesUnitOfWork } from '../ports/gates-unit-of-work.js';
import { GateRepository } from '../ports/gate.repository.js';

const ENTITY = 'gate';

@Injectable()
export class CreateGateUseCase {
  constructor(private readonly unitOfWork: GatesUnitOfWork) {}

  execute(
    actor: CmsPrincipal,
    contractId: string,
    name: string,
    type: GateType = DEFAULT_GATE_TYPE,
  ): Promise<Gate> {
    const trimmed = name.trim();

    return this.unitOfWork.run(async (tx) => {
      if (!(await tx.contracts.findActiveById(contractId))) {
        throw new ContractNotFoundError();
      }
      if (await tx.gates.existsActiveName(contractId, trimmed)) {
        throw new GateNameTakenError();
      }

      const gate = await tx.gates.create({ contractId, name: trimmed, type });
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.create`,
        entityType: ENTITY,
        entityId: gate.id,
        after: gateSnapshot(gate),
      });
      return gate;
    });
  }
}

@Injectable()
export class ListGatesUseCase {
  constructor(
    private readonly contracts: ContractRepository,
    private readonly gates: GateRepository,
  ) {}

  async execute(contractId: string): Promise<Gate[]> {
    if (!(await this.contracts.findActiveById(contractId))) {
      throw new ContractNotFoundError();
    }
    return this.gates.listActiveByContract(contractId);
  }
}

/** Changes the name and, when given, the type. */
@Injectable()
export class UpdateGateUseCase {
  constructor(private readonly unitOfWork: GatesUnitOfWork) {}

  execute(
    actor: CmsPrincipal,
    contractId: string,
    gateId: string,
    name: string,
    type?: GateType,
  ): Promise<Gate> {
    const trimmed = name.trim();

    return this.unitOfWork.run(async (tx) => {
      if (!(await tx.contracts.findActiveById(contractId))) {
        throw new ContractNotFoundError();
      }
      const before = await tx.gates.findActiveById(contractId, gateId);
      if (!before) throw new GateNotFoundError();
      if (await tx.gates.existsActiveName(contractId, trimmed, gateId)) {
        throw new GateNameTakenError();
      }

      const after = await tx.gates.update(gateId, {
        name: trimmed,
        type: type ?? before.type,
      });
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.update`,
        entityType: ENTITY,
        entityId: gateId,
        before: gateSnapshot(before),
        after: gateSnapshot(after),
      });
      return after;
    });
  }
}

/** Soft delete: the gate disappears from the CMS but its access events are kept. */
@Injectable()
export class DeleteGateUseCase {
  constructor(
    private readonly unitOfWork: GatesUnitOfWork,
    private readonly clock: Clock,
  ) {}

  async execute(
    actor: CmsPrincipal,
    contractId: string,
    gateId: string,
  ): Promise<void> {
    await this.unitOfWork.run(async (tx) => {
      if (!(await tx.contracts.findActiveById(contractId))) {
        throw new ContractNotFoundError();
      }
      const gate = await tx.gates.lockActiveById(contractId, gateId);
      if (!gate) throw new GateNotFoundError();
      if (await tx.gates.hasActuator(gateId)) throw new GateHasActuatorError();

      await tx.gates.softDelete(gateId, this.clock.now());
      await tx.audit.record({
        actorType: 'cms_user',
        actorId: actor.id,
        action: `${ENTITY}.delete`,
        entityType: ENTITY,
        entityId: gateId,
        before: gateSnapshot(gate),
      });
    });
  }
}
