import type { Actor } from '../../shared/application/actor.js';
import type { AuditActorType } from '../../shared/application/ports/audit-trail.js';
import {
  MemberNotManageableError,
  SetByAdministrationError,
} from './membership-errors.js';
import type { Membership, MembershipRole } from './membership.js';

/**
 * What a primary member may do from the app (docs/architecture.md, section 4.4). CMS users
 * may do all of it. That the actor is an active primary of the unit is checked separately,
 * since it needs the database.
 */

/** Primary members manage secondary members and employees, never other primaries. */
export function assertMayManage(actor: Actor, target: Membership): void {
  if (actor.type === 'member' && target.role === 'primary') {
    throw new MemberNotManageableError();
  }
}

export function assertMayAssignRole(actor: Actor, role: MembershipRole): void {
  if (actor.type === 'member' && role === 'primary') {
    throw new MemberNotManageableError();
  }
}

/** The administration keeps the final say over what it set. */
export function assertMayUndo(
  actor: Actor,
  setBy: AuditActorType | null,
): void {
  if (actor.type === 'member' && setBy === 'cms_user') {
    throw new SetByAdministrationError();
  }
}

/**
 * "María Gómez Pérez" → "María G.": enough for a primary member to recognise who they are
 * adding, without the app revealing anyone's full name from a phone number.
 */
export function partialName(fullName: string): string {
  const [first, second] = fullName.trim().split(/\s+/);
  return second ? `${first} ${second[0]!.toUpperCase()}.` : (first ?? '');
}
