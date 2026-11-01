import type { OpenCommand } from '../../domain/remote-opening.js';

/** The device link isn't configured: no command can reach a controller. */
export class OpeningCommandsUnavailableError extends Error {
  constructor() {
    super('The device link is not configured');
    this.name = 'OpeningCommandsUnavailableError';
  }
}

/** Sends open commands to controllers (over MQTT, `bluty/{id}/cmd/open`). */
export abstract class OpeningCommands {
  /** False when the API runs without the device link. */
  abstract get available(): boolean;
  /**
   * Resolves once the broker has the command. May take long, or never settle, while the
   * broker is down: callers bound it. Throws OpeningCommandsUnavailableError without a link.
   */
  abstract send(controllerId: string, command: OpenCommand): Promise<void>;
}
