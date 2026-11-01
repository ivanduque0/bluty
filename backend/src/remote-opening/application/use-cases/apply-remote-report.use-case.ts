import { Injectable } from '@nestjs/common';
import { AccessEventRepository } from '../../../access-events/application/ports/access-event.repository.js';
import { parseRemoteReport } from '../../domain/remote-opening.js';
import { PendingOpenings } from '../ports/pending-openings.js';

export type RemoteReportIgnoredReason =
  'invalid_payload' | 'gate_not_driven' | 'unknown_opening';

export type RemoteReportOutcome =
  | { status: 'applied' }
  | { status: 'ignored'; reason: RemoteReportIgnoredReason };

// Controller ids are UUIDs (the column is uuid); anything else in a topic can't drive a gate.
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/**
 * A controller's answer to a remote opening, from `events/access` (ADR-0015): recorded on
 * the opening's event and handed to the request waiting for it. Only for gates the
 * controller drives, and only for remote openings of that gate.
 */
@Injectable()
export class ApplyRemoteReportUseCase {
  constructor(
    private readonly events: AccessEventRepository,
    private readonly pending: PendingOpenings,
  ) {}

  async execute(
    controllerId: string,
    payload: unknown,
  ): Promise<RemoteReportOutcome> {
    const report = parseRemoteReport(payload);
    if (!report) return ignored('invalid_payload');
    if (
      !UUID.test(controllerId) ||
      !(await this.events.isGateDrivenBy(controllerId, report.gateId))
    ) {
      return ignored('gate_not_driven');
    }
    // Recorded first: the waiting request only completes what's already stored.
    const matched = await this.events.applyRemoteReport({
      eventId: report.eventId,
      gateId: report.gateId,
      result: report.reply.result,
    });
    if (!matched) return ignored('unknown_opening');
    // Not awaited (it may go through Redis): MQTT handlers must be quick. It never throws.
    void this.pending.resolve(report.eventId, report.reply);
    return { status: 'applied' };
  }
}

function ignored(reason: RemoteReportIgnoredReason): RemoteReportOutcome {
  return { status: 'ignored', reason };
}
