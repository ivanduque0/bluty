import type { Actor } from '../../shared/application/actor.js';
import { NotPrimaryOfUnitError } from '../domain/membership-errors.js';
import type { MembershipRepository } from './ports/membership.repository.js';

/**
 * App actors must act through an active, non-suspended primary membership of the unit.
 * Use cases call this inside their transaction, so a primary removed or suspended
 * meanwhile can't slip through. CMS actors always pass.
 */
export async function assertActsForUnit(
  memberships: MembershipRepository,
  actor: Actor,
  unitId: string | undefined,
): Promise<void> {
  if (actor.type !== 'member') return;
  const acting = unitId ? await memberships.findActive(unitId, actor.id) : null;
  if (!acting || acting.role !== 'primary' || acting.suspendedAt) {
    throw new NotPrimaryOfUnitError();
  }
}
