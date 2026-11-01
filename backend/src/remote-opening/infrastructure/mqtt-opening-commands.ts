import { Injectable } from '@nestjs/common';
import {
  MqttConnection,
  MqttUnavailableError,
} from '../../shared/infrastructure/mqtt/mqtt-connection.js';
import { controllerTopics } from '../../shared/infrastructure/mqtt/topics.js';
import {
  OpeningCommands,
  OpeningCommandsUnavailableError,
} from '../application/ports/opening-commands.js';
import type { OpenCommand } from '../domain/remote-opening.js';

/** Open commands on `bluty/{id}/cmd/open`, QoS 1 (docs/architecture.md §6). */
@Injectable()
export class MqttOpeningCommands extends OpeningCommands {
  constructor(private readonly mqtt: MqttConnection) {
    super();
  }

  /** Off while disconnected from the broker too: a command would only wait out the timeout. */
  get available(): boolean {
    return this.mqtt.enabled && this.mqtt.connected;
  }

  async send(controllerId: string, command: OpenCommand): Promise<void> {
    try {
      await this.mqtt.publish(
        controllerTopics(controllerId).openCommand,
        command,
      );
    } catch (error) {
      if (error instanceof MqttUnavailableError) {
        throw new OpeningCommandsUnavailableError();
      }
      throw error;
    }
  }
}
