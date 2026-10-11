import type { MembershipRole } from '../../../access/domain/access-policy.js';
import type { AppUser } from '../../../memberships/domain/membership.js';

/** What the app shows about one of the user's memberships. */
export interface AppMembershipView {
  id: string;
  role: MembershipRole;
  /** Suspended members can use the app; the app tells them when they try to open. */
  suspended: boolean;
  unit: { id: string; label: string };
  contract: { id: string; name: string; timezone: string };
}

/** Read-only view of app users (owned by memberships) for authentication. */
export abstract class AppAccountRepository {
  abstract findByPhone(phone: string): Promise<AppUser | null>;
  abstract findById(id: string): Promise<AppUser | null>;
  /**
   * Memberships that give the user a place in the app: not deleted, in active units of
   * active contracts. Suspended ones are included. Ordered by contract name, then unit label.
   */
  abstract listMemberships(userId: string): Promise<AppMembershipView[]>;
}
