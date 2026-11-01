import { Injectable, Logger } from '@nestjs/common';
import { Clock } from '../../../shared/application/ports/clock.js';
import { checkOccurredAt } from '../../domain/access-event.js';
import { parseControllerEvent } from '../../domain/controller-event.js';
import { AccessEventRepository } from '../ports/access-event.repository.js';

export type ControllerEventIgnoredReason =
  | 'invalid_payload'
  | 'gate_not_driven'
  | 'membership_not_found'
  | 'membership_not_in_contract'
  | 'occurred_in_future'
  | 'too_old'
  | 'event_id_conflict';

export type ControllerEventOutcome =
  | { status: 'stored' | 'duplicate' }
  | { status: 'ignored'; reason: ControllerEventIgnoredReason };

// Controller ids are UUIDs (the column is uuid); anything else in a topic can't drive a gate.
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/**
 * A BLE opening reported by the controller over MQTT: the backup for when the app never
 * reports it. The app's report of the same event always wins (ADR-0003). A controller may
 * only report the gates it drives, for members of their contract.
 */
@Injectable()
export class ReportControllerEventUseCase {
  private readonly logger = new Logger(ReportControllerEventUseCase.name);

  constructor(
    private readonly events: AccessEventRepository,
    private readonly clock: Clock,
  ) {}

  async execute(
    controllerId: string,
    payload: unknown,
  ): Promise<ControllerEventOutcome> {
    const event = parseControllerEvent(payload);
    if (!event) return ignored('invalid_payload');
    if (!UUID.test(controllerId)) return ignored('gate_not_driven');

    const { gate, membership } = await this.events.findControllerEventContext(
      controllerId,
      event.gateId,
      event.membershipId,
    );
    if (!gate) return ignored('gate_not_driven');
    if (!membership) return ignored('membership_not_found');
    if (membership.contractId !== gate.contractId) {
      return ignored('membership_not_in_contract');
    }
    const timeProblem = checkOccurredAt(event.occurredAt, this.clock.now());
    if (timeProblem) return ignored(timeProblem);

    const outcome = await this.events.ingestFromController({
      ...event,
      snapshot: {
        userFullName: membership.userFullName,
        userPhone: membership.userPhone,
        unitLabel: membership.unitLabel,
        contractName: membership.contractName,
        gateName: gate.name,
      },
    });
    if (outcome.status === 'conflict') return ignored('event_id_conflict');
    if (
      outcome.status === 'duplicate' &&
      outcome.storedOccurredAt.getTime() !== event.occurredAt.getTime()
    ) {
      // Both carry the phone's timestamp (ADR-0003): a difference points to a bug.
      this.logger.warn(
        `Event ${event.id}: occurredAt ${event.occurredAt.toISOString()} from controller ${controllerId} differs from stored ${outcome.storedOccurredAt.toISOString()}`,
      );
    }
    return { status: outcome.status };
  }
}

function ignored(reason: ControllerEventIgnoredReason): ControllerEventOutcome {
  return { status: 'ignored', reason };
}
