import { Injectable } from '@nestjs/common';
import type { Actor } from '../../../shared/application/actor.js';
import { NotPrimaryOfUnitError } from '../../domain/membership-errors.js';
import { MembershipRepository } from '../ports/membership.repository.js';

/**
 * Turns the logged-in app user into the actor for a unit: their primary membership there.
 * Users who aren't an active primary of the unit get the same error whether or not the
 * unit exists, so the app can't be used to probe other units.
 */
@Injectable()
export class ResolveActingPrimaryUseCase {
  constructor(private readonly memberships: MembershipRepository) {}

  async execute(userId: string, unitId: string): Promise<Actor> {
    const membership = await this.memberships.findActiveForUser(unitId, userId);
    if (
      !membership ||
      membership.role !== 'primary' ||
      membership.suspendedAt
    ) {
      throw new NotPrimaryOfUnitError();
    }
    return { type: 'member', id: membership.id };
  }
}
