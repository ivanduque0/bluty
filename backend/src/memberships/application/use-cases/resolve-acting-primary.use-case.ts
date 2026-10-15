import { Injectable } from '@nestjs/common';
import { ContractRepository } from '../../../contracts/application/ports/contract.repository.js';
import type { Actor } from '../../../shared/application/actor.js';
import { UnitRepository } from '../../../units/application/ports/unit.repository.js';
import { NotPrimaryOfUnitError } from '../../domain/membership-errors.js';
import { MembershipRepository } from '../ports/membership.repository.js';

/**
 * Turns the logged-in app user into the actor for a unit: their primary membership there.
 * The unit must belong to the contract in the path, and neither may be deleted (deleting
 * them leaves the memberships in place). Anyone else gets the same error whether or not
 * the contract or unit exists, so the app can't be used to probe other units.
 */
@Injectable()
export class ResolveActingPrimaryUseCase {
  constructor(
    private readonly memberships: MembershipRepository,
    private readonly contracts: ContractRepository,
    private readonly units: UnitRepository,
  ) {}

  async execute(
    userId: string,
    contractId: string,
    unitId: string,
  ): Promise<Actor> {
    const [contract, unit, membership] = await Promise.all([
      this.contracts.findActiveById(contractId),
      this.units.findActiveById(contractId, unitId),
      this.memberships.findActiveForUser(unitId, userId),
    ]);
    if (
      !contract ||
      !unit ||
      !membership ||
      membership.role !== 'primary' ||
      membership.suspendedAt
    ) {
      throw new NotPrimaryOfUnitError();
    }
    return { type: 'member', id: membership.id };
  }
}
