import { Injectable } from '@nestjs/common';
import { Clock } from '../../../shared/application/ports/clock.js';
import {
  parseStatusReport,
  silenceCutoff,
} from '../../domain/controller-status.js';
import { ControllerStatusRepository } from '../ports/controller-status.repository.js';

/**
 * updated: the controller's state changed. ignored: no online controller has that id.
 * invalid: the payload isn't a status report.
 */
export type StatusReportOutcome = 'updated' | 'ignored' | 'invalid';

// Controller ids are UUIDs; anything else in the topic can't be one (and the column is uuid).
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** A controller's heartbeat or Last Will, from `bluty/{id}/status`. */
@Injectable()
export class ReportControllerStatusUseCase {
  constructor(
    private readonly statuses: ControllerStatusRepository,
    private readonly clock: Clock,
  ) {}

  async execute(
    controllerId: string,
    payload: unknown,
  ): Promise<StatusReportOutcome> {
    const report = parseStatusReport(payload);
    if (!report) return 'invalid';
    if (!UUID.test(controllerId)) return 'ignored';

    const updated = report.online
      ? await this.statuses.markOnline(controllerId, {
          seenAt: this.clock.now(),
          firmwareVersion: report.firmwareVersion,
          rssi: report.rssi,
        })
      : await this.statuses.markOffline(controllerId);
    return updated ? 'updated' : 'ignored';
  }
}

/** For controllers that vanished without their Last Will reaching the broker. */
@Injectable()
export class MarkSilentControllersOfflineUseCase {
  constructor(
    private readonly statuses: ControllerStatusRepository,
    private readonly clock: Clock,
  ) {}

  /** How many were marked offline. */
  execute(): Promise<number> {
    return this.statuses.markSilentOffline(silenceCutoff(this.clock.now()));
  }
}
