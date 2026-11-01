import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import { isRemoteReport } from '../../access-events/domain/controller-event.js';
import { MqttConnection } from '../../shared/infrastructure/mqtt/mqtt-connection.js';
import {
  ALL_ACCESS_EVENTS,
  controllerIdOf,
} from '../../shared/infrastructure/mqtt/topics.js';
import { ApplyRemoteReportUseCase } from '../application/use-cases/apply-remote-report.use-case.js';

/**
 * Controllers' answers to remote openings, on `bluty/{id}/events/access` with
 * `"channel": "remote"` (ADR-0015). The BLE reports on the same topic are access events'.
 */
@Injectable()
export class RemoteReportsListener implements OnModuleInit {
  private readonly logger = new Logger(RemoteReportsListener.name);

  constructor(
    private readonly mqtt: MqttConnection,
    private readonly applyReport: ApplyRemoteReportUseCase,
  ) {}

  async onModuleInit(): Promise<void> {
    await this.mqtt.subscribe(ALL_ACCESS_EVENTS, (topic, payload) =>
      this.onEvent(topic, payload),
    );
  }

  private async onEvent(topic: string, payload: unknown): Promise<void> {
    const controllerId = controllerIdOf(topic);
    if (!controllerId || !isRemoteReport(payload)) return;
    const outcome = await this.applyReport.execute(controllerId, payload);
    if (outcome.status === 'ignored') {
      this.logger.warn(`Remote report on ${topic} ignored: ${outcome.reason}`);
    }
  }
}
