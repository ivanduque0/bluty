import { Injectable, Logger } from '@nestjs/common';
import { requireBoundDevice } from '../../../app-auth/application/bound-device.js';
import type { AppPrincipal } from '../../../app-auth/application/ports/app-access-token-issuer.js';
import { UserDeviceRepository } from '../../../app-auth/application/ports/user-device.repository.js';
import { Clock } from '../../../shared/application/ports/clock.js';
import {
  checkReportedEvent,
  type RejectionReason,
  type ReportedEvent,
} from '../../domain/access-event.js';
import { AccessEventRepository } from '../ports/access-event.repository.js';

export type EventReportResult =
  | { eventId: string; status: 'stored' | 'duplicate' }
  | { eventId: string; status: 'rejected'; reason: RejectionReason };

/**
 * Stores the BLE attempts the app queued while offline (ADR-0003), each exactly once. Every
 * event gets its own result, so valid ones are kept even when others are rejected, and the
 * app can empty its queue: stored, duplicate and rejected events must not be sent again.
 */
@Injectable()
export class ReportAppEventsUseCase {
  private readonly logger = new Logger(ReportAppEventsUseCase.name);

  constructor(
    private readonly events: AccessEventRepository,
    private readonly devices: UserDeviceRepository,
    private readonly clock: Clock,
  ) {}

  async execute(
    principal: AppPrincipal,
    deviceIdentifier: string,
    reported: ReportedEvent[],
  ): Promise<EventReportResult[]> {
    const device = await requireBoundDevice(
      this.devices,
      principal,
      deviceIdentifier,
    );
    const [memberships, gates] = await Promise.all([
      this.events.findMembershipsOfUser(principal.userId, [
        ...new Set(reported.map((e) => e.membershipId)),
      ]),
      this.events.findGates([...new Set(reported.map((e) => e.gateId))]),
    ]);
    const contractOfMembership = new Map(
      memberships.map((m) => [m.id, m.contractId]),
    );
    const contractOfGate = new Map(gates.map((g) => [g.id, g.contractId]));
    const now = this.clock.now();

    const results: EventReportResult[] = [];
    // One at a time: a batch may repeat an event, and the second copy must see the first.
    for (const event of reported) {
      const contractId = contractOfMembership.get(event.membershipId);
      const rejection: RejectionReason | null = !contractId
        ? 'membership_not_found'
        : contractOfGate.get(event.gateId) !== contractId
          ? 'gate_not_in_contract'
          : checkReportedEvent(event, now);
      if (rejection) {
        results.push({
          eventId: event.id,
          status: 'rejected',
          reason: rejection,
        });
        continue;
      }

      const outcome = await this.events.ingestFromApp({
        ...event,
        deviceIdentifier: device.deviceIdentifier,
      });
      if (outcome.status === 'conflict') {
        results.push({
          eventId: event.id,
          status: 'rejected',
          reason: 'event_id_conflict',
        });
        continue;
      }
      if (
        outcome.status === 'duplicate' &&
        outcome.storedOccurredAt.getTime() !== event.occurredAt.getTime()
      ) {
        // Both reports carry the phone's timestamp; a difference points to a bug or a
        // modified app (ADR-0003). The stored value is kept.
        this.logger.warn(
          `Event ${event.id}: occurredAt ${event.occurredAt.toISOString()} differs from stored ${outcome.storedOccurredAt.toISOString()}`,
        );
      }
      results.push({ eventId: event.id, status: outcome.status });
    }
    return results;
  }
}
