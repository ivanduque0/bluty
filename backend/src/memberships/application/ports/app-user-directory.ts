import type { AppUserCursor } from '../../domain/app-user-cursor.js';
import type { MembershipRole } from '../../domain/membership.js';

/**
 * One membership of an app user, as the CMS lists them: a person in two units is two
 * rows, each naming its unit and contract.
 */
export interface AppUserMembershipRow {
  membershipId: string;
  role: MembershipRole;
  suspended: boolean;
  unitId: string;
  unitLabel: string;
  contractId: string;
  contractName: string;
  userId: string;
  fullName: string;
  phone: string;
  email: string | null;
}

export interface AppUserMembershipPage {
  items: AppUserMembershipRow[];
  nextCursor: AppUserCursor | null;
}

export interface AppUserFilters {
  /** Name or phone of the person (personSearch). */
  search?: string;
  /** Only memberships in this contract. */
  contractId?: string;
}

/** Read side of app users for the CMS: their active memberships, across all buildings. */
export abstract class AppUserDirectory {
  /**
   * Active memberships (in live units and contracts), alphabetically by person, narrowed
   * by the filters given.
   */
  abstract search(
    filters: AppUserFilters,
    page: { cursor: AppUserCursor | null; limit: number },
  ): Promise<AppUserMembershipPage>;
}
