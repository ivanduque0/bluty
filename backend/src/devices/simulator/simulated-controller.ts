import { connectAsync, type MqttClient } from 'mqtt';
import {
  ACCESS_DIRECTIONS,
  type AccessDirection,
} from '../../access-events/domain/access-event.js';
import type { ControllerFailureReason } from '../../access-events/domain/controller-event.js';
import type { OpenCommand } from '../../remote-opening/domain/remote-opening.js';
import { controllerTopics } from '../../shared/infrastructure/mqtt/topics.js';
import { HEARTBEAT_INTERVAL_MS } from '../domain/controller-status.js';

/**
 * An `online` controller without the hardware, for demos and end-to-end tests: it speaks
 * the same MQTT as the firmware will (docs/architecture.md §4.1, §4.8 and §6), so the backend
 * can't tell them apart. It never drives an actuator: it answers each `cmd/open` with what
 * it was told to.
 */

/** What the broker publishes for it when it drops without a DISCONNECT. */
export const LAST_WILL = JSON.stringify({ online: false });

export function heartbeatFor(device: { firmware: string; rssi: number }) {
  return { online: true, firmware: device.firmware, rssi: device.rssi };
}

/** The answer to a `cmd/open`: `granted`, or `failed` with the actuator's reason. */
export function remoteReportFor(
  command: OpenCommand,
  fail: ControllerFailureReason | null,
) {
  return {
    eventId: command.eventId,
    channel: 'remote',
    gateId: command.gateId,
    result: fail ? 'failed' : 'granted',
    reason: fail,
  };
}

/** A BLE opening as the app's signed command describes it (ADR-0011). */
export interface BleOpening {
  eventId: string;
  gateId: string;
  membershipId: string;
  deviceIdentifier: string;
  direction: AccessDirection;
  /** The phone's clock, which the app sends in the command. */
  occurredAt: Date;
}

/** The controller's report of a BLE opening, with what happened at the gate. */
export function bleReportFor(
  opening: BleOpening,
  fail: ControllerFailureReason | null,
) {
  return {
    eventId: opening.eventId,
    gateId: opening.gateId,
    membershipId: opening.membershipId,
    deviceIdentifier: opening.deviceIdentifier,
    direction: opening.direction,
    occurredAt: opening.occurredAt.getTime(),
    result: fail ? 'failed' : 'granted',
    reason: fail,
  };
}

export type ReadCommand =
  | { kind: 'command'; command: OpenCommand }
  | { kind: 'expired'; command: OpenCommand }
  | { kind: 'invalid' };

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/**
 * A `cmd/open` payload checked as the firmware must: a malformed one is dropped, and one past
 * its `expiresAt` is never acted on, since nobody waits for it any more (ADR-0015).
 */
export function readOpenCommand(payload: unknown, now: number): ReadCommand {
  if (typeof payload !== 'object' || payload === null) {
    return { kind: 'invalid' };
  }
  const { eventId, gateId, direction, expiresAt } = payload as Record<
    string,
    unknown
  >;
  if (!isUuid(eventId) || !isUuid(gateId)) return { kind: 'invalid' };
  if (!(ACCESS_DIRECTIONS as readonly unknown[]).includes(direction)) {
    return { kind: 'invalid' };
  }
  if (!Number.isSafeInteger(expiresAt)) return { kind: 'invalid' };

  const command: OpenCommand = {
    eventId,
    gateId,
    direction: direction as AccessDirection,
    expiresAt: expiresAt as number,
  };
  return now >= command.expiresAt
    ? { kind: 'expired', command }
    : { kind: 'command', command };
}

export interface SimulatedControllerOptions {
  /** Also its certificate's CN and its MQTT client id. */
  controllerId: string;
  brokerUrl: string;
  /** PEM contents of the local CA and of the controller's certificate and key. */
  ca: string;
  cert: string;
  key: string;
  heartbeatIntervalMs?: number;
  firmware?: string;
  rssi?: number;
  /** Answer every command with this failure instead of `granted`. */
  fail?: ControllerFailureReason | null;
  /** False: never answer, so the backend's wait ends in `controller_timeout`. */
  reply?: boolean;
  /** How long "the actuator" takes before the answer goes out. */
  replyDelayMs?: number;
  /** A client id other than the controller id, for a one-off connection (see `ble-open`). */
  clientId?: string;
  /** False: no heartbeats and no cmd/open subscription, only reports. */
  listen?: boolean;
  log?: (message: string) => void;
}

export const DEFAULT_FIRMWARE = 'simulator-1.0.0';
export const DEFAULT_RSSI = -60;

export class SimulatedController {
  private heartbeatTimer: NodeJS.Timeout | null = null;
  private stopped = false;
  private readonly replyTimers = new Set<NodeJS.Timeout>();
  private readonly topics: ReturnType<typeof controllerTopics>;
  private readonly log: (message: string) => void;

  private constructor(
    private readonly client: MqttClient,
    private readonly options: SimulatedControllerOptions,
  ) {
    this.topics = controllerTopics(options.controllerId);
    this.log = options.log ?? ((message) => console.log(message));
  }

  /**
   * Connects with the controller's certificate and its Last Will. Rejects when the broker
   * can't be reached or refuses the certificate; once connected, it reconnects on its own,
   * as the firmware does.
   */
  static async connect(
    options: SimulatedControllerOptions,
  ): Promise<SimulatedController> {
    const listen = options.listen ?? true;
    const client = await connectAsync(
      options.brokerUrl,
      {
        protocolVersion: 5,
        clientId: options.clientId ?? options.controllerId,
        ca: options.ca,
        cert: options.cert,
        key: options.key,
        reconnectPeriod: 2_000,
        connectTimeout: 5_000,
        // A connection that only reports must not mark the controller offline when it ends.
        will: listen
          ? {
              topic: controllerTopics(options.controllerId).status,
              payload: Buffer.from(LAST_WILL),
              qos: 1,
              retain: false,
            }
          : undefined,
      },
      // The first connection fails fast, with the reason, instead of retrying forever.
      false,
    );
    const controller = new SimulatedController(client, options);
    if (listen) await controller.listen();
    return controller;
  }

  private async listen(): Promise<void> {
    this.client.on('message', (topic, message) => {
      if (topic === this.topics.openCommand) this.onOpenCommand(message);
    });
    // After a reconnect the broker may deliver the old connection's Last Will first, so a
    // heartbeat goes out on every connection (docs/architecture.md §4.8).
    this.client.on('connect', () => void this.heartbeat());
    this.client.on('error', (error) =>
      this.log(`MQTT error: ${error.message}`),
    );

    await this.client.subscribeAsync(this.topics.openCommand, { qos: 1 });
    await this.heartbeat();
    this.heartbeatTimer = setInterval(
      () => void this.heartbeat(),
      this.options.heartbeatIntervalMs ?? HEARTBEAT_INTERVAL_MS,
    );
  }

  async heartbeat(): Promise<void> {
    const payload = heartbeatFor({
      firmware: this.options.firmware ?? DEFAULT_FIRMWARE,
      rssi: this.options.rssi ?? DEFAULT_RSSI,
    });
    await this.publish(this.topics.status, payload);
    this.log(`heartbeat ${JSON.stringify(payload)}`);
  }

  /** Reports a BLE opening on `events/access`, as after a phone opened the gate. */
  async reportBleOpening(
    opening: BleOpening,
    fail: ControllerFailureReason | null = null,
  ): Promise<void> {
    const payload = bleReportFor(opening, fail);
    await this.publish(this.topics.accessEvents, payload);
    this.log(`BLE report ${JSON.stringify(payload)}`);
  }

  /**
   * Graceful: a DISCONNECT, so the broker drops the Last Will. Otherwise the socket is just
   * closed, as when power or Wi-Fi is lost, and the broker publishes the Last Will: the CMS
   * shows the controller offline at once.
   */
  async stop({ graceful }: { graceful: boolean }): Promise<void> {
    if (this.stopped) return;
    this.stopped = true;
    if (this.heartbeatTimer) clearInterval(this.heartbeatTimer);
    for (const timer of this.replyTimers) clearTimeout(timer);
    this.replyTimers.clear();
    // Forced end destroys the socket without a DISCONNECT and stops reconnecting.
    await this.client.endAsync(!graceful);
  }

  private onOpenCommand(message: Buffer): void {
    let payload: unknown;
    try {
      payload = JSON.parse(message.toString());
    } catch {
      payload = null;
    }
    const read = readOpenCommand(payload, Date.now());
    if (read.kind === 'invalid') {
      this.log('cmd/open ignored: not a valid command');
      return;
    }
    const { command } = read;
    if (read.kind === 'expired') {
      this.log(`cmd/open ${command.eventId} ignored: expired`);
      return;
    }
    this.log(
      `cmd/open ${command.eventId} gate ${command.gateId} ${command.direction}`,
    );
    if (this.options.reply === false) {
      this.log(`cmd/open ${command.eventId}: no reply (--no-reply)`);
      return;
    }
    // Checked on arrival only: a slow actuator can make the answer late, and the backend
    // still records a late `granted` (ADR-0015).
    const timer = setTimeout(() => {
      this.replyTimers.delete(timer);
      const report = remoteReportFor(command, this.options.fail ?? null);
      this.publish(this.topics.accessEvents, report).then(
        () => this.log(`remote report ${JSON.stringify(report)}`),
        (error: Error) =>
          this.log(`remote report ${command.eventId} lost: ${error.message}`),
      );
    }, this.options.replyDelayMs ?? 0);
    this.replyTimers.add(timer);
  }

  private async publish(topic: string, payload: object): Promise<void> {
    await this.client.publishAsync(topic, JSON.stringify(payload), { qos: 1 });
  }
}

function isUuid(value: unknown): value is string {
  return typeof value === 'string' && UUID.test(value);
}
