import {
  Injectable,
  Logger,
  OnApplicationBootstrap,
  OnModuleDestroy,
  OnModuleInit,
} from '@nestjs/common';
import { MqttConnection } from '../../shared/infrastructure/mqtt/mqtt-connection.js';
import {
  ALL_STATUS,
  controllerIdOf,
} from '../../shared/infrastructure/mqtt/topics.js';
import {
  MarkSilentControllersOfflineUseCase,
  ReportControllerStatusUseCase,
} from '../application/use-cases/controller-status.use-cases.js';
import { HEARTBEAT_INTERVAL_MS } from '../domain/controller-status.js';

/**
 * Keeps the controllers' status up to date: their heartbeats and Last Wills over MQTT, and a
 * sweep every heartbeat interval for those that went silent.
 */
@Injectable()
export class ControllerStatusMonitor
  implements OnModuleInit, OnApplicationBootstrap, OnModuleDestroy
{
  private readonly logger = new Logger(ControllerStatusMonitor.name);
  private sweepTimer: NodeJS.Timeout | null = null;

  constructor(
    private readonly mqtt: MqttConnection,
    private readonly reportStatus: ReportControllerStatusUseCase,
    private readonly markSilentOffline: MarkSilentControllersOfflineUseCase,
  ) {}

  async onModuleInit(): Promise<void> {
    await this.mqtt.subscribe(ALL_STATUS, (topic, payload) =>
      this.onStatus(topic, payload),
    );
  }

  onApplicationBootstrap(): void {
    this.sweepTimer = setInterval(
      () => void this.sweep(),
      HEARTBEAT_INTERVAL_MS,
    );
    // Never what keeps the process alive.
    this.sweepTimer.unref();
  }

  onModuleDestroy(): void {
    if (this.sweepTimer) clearInterval(this.sweepTimer);
  }

  private async onStatus(topic: string, payload: unknown): Promise<void> {
    const controllerId = controllerIdOf(topic);
    if (!controllerId) return;
    const outcome = await this.reportStatus.execute(controllerId, payload);
    if (outcome === 'ignored') {
      this.logger.warn(
        `Status on ${topic} ignored: no online controller has that id`,
      );
    } else if (outcome === 'invalid') {
      this.logger.warn(`Status on ${topic} ignored: not a status report`);
    }
  }

  private async sweep(): Promise<void> {
    try {
      const count = await this.markSilentOffline.execute();
      if (count > 0) {
        this.logger.log(`${count} controller(s) offline: no heartbeat`);
      }
    } catch (error) {
      this.logger.error(
        'Sweep for silent controllers failed',
        error instanceof Error ? error.stack : String(error),
      );
    }
  }
}
