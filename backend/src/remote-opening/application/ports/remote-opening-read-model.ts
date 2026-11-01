import type { MembershipSnapshot } from '../../../access/domain/access-policy.js';

/** A membership with what the access rules need and the names the event is recorded with. */
export interface OpeningMembership {
  id: string;
  unitId: string;
  /** Deleted, suspended or expired ones too: the access rules deny them, with a reason. */
  snapshot: MembershipSnapshot;
  contractTimeZone: string;
  names: {
    userFullName: string;
    userPhone: string;
    unitLabel: string;
    contractName: string;
  };
}

export interface OpeningGate {
  id: string;
  contractId: string;
  name: string;
}

/** What a remote opening reads from other features' data, in one place. */
export abstract class RemoteOpeningReadModel {
  /** Null unless the membership exists and belongs to this user. */
  abstract findMembershipOfUser(
    userId: string,
    membershipId: string,
  ): Promise<OpeningMembership | null>;
  /** Null for unknown and deleted gates. */
  abstract findGate(gateId: string): Promise<OpeningGate | null>;
  /**
   * The controller to send the command to: among those linked to the gate's actuator, with
   * internet (`connectivity = online`) and connected (`status = online`), the one heard from
   * last. Null when there's none.
   */
  abstract findReachableController(gateId: string): Promise<string | null>;
}
