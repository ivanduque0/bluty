import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import { MqttConnection } from '../../shared/infrastructure/mqtt/mqtt-connection.js';
import {
  ALL_ACCESS_EVENTS,
  controllerIdOf,
} from '../../shared/infrastructure/mqtt/topics.js';
import { ReportControllerEventUseCase } from '../application/use-cases/report-controller-event.use-case.js';
import { isRemoteReport } from '../domain/controller-event.js';

/**
 * The BLE openings controllers report on `bluty/{id}/events/access` (ADR-0003). Their
 * answers to remote openings share the topic and are left to remote opening.
 */
@Injectable()
export class ControllerEventsListener implements OnModuleInit {
  private readonly logger = new Logger(ControllerEventsListener.name);

  constructor(
    private readonly mqtt: MqttConnection,
    private readonly reportEvent: ReportControllerEventUseCase,
  ) {}

  async onModuleInit(): Promise<void> {
    await this.mqtt.subscribe(ALL_ACCESS_EVENTS, (topic, payload) =>
      this.onEvent(topic, payload),
    );
  }

  private async onEvent(topic: string, payload: unknown): Promise<void> {
    const controllerId = controllerIdOf(topic);
    if (!controllerId || isRemoteReport(payload)) return;
    const outcome = await this.reportEvent.execute(controllerId, payload);
    if (outcome.status === 'ignored') {
      this.logger.warn(`Event on ${topic} ignored: ${outcome.reason}`);
    }
  }
}
