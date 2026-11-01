import {
  Inject,
  Injectable,
  Logger,
  OnApplicationBootstrap,
  OnModuleDestroy,
} from '@nestjs/common';
import { connect, type IPublishPacket, type MqttClient } from 'mqtt';
import { topicMatches } from './topics.js';

export interface MqttOptions {
  url: string;
  /** PEM contents of the local CA and of the backend's client certificate and key. */
  ca: string;
  cert: string;
  key: string;
  clientId: string;
  /** How long the broker keeps the session (subscriptions, queued messages) while offline. */
  sessionExpirySeconds: number;
}

/** Null when MQTT_URL is unset: the API runs without the device link. */
export const MQTT_OPTIONS = Symbol('MQTT_OPTIONS');

/** Receives a message's topic and its JSON payload, already parsed. */
export type MqttMessageHandler = (
  topic: string,
  payload: unknown,
) => Promise<void> | void;

export class MqttUnavailableError extends Error {
  constructor() {
    super('The device link is not configured (MQTT_URL is unset)');
    this.name = 'MqttUnavailableError';
  }
}

// MQTT 5 PUBACK reason codes.
const SUCCESS = 0;
const UNSPECIFIED_ERROR = 0x80;

/**
 * The API's connection to the MQTT broker (ADR-0002): mutual TLS, MQTT 5, a persistent
 * session, QoS 1 and JSON payloads. Features use it from their own adapters; topics are in
 * topics.ts.
 *
 * A message is acknowledged only after its handlers have finished, so the broker redelivers
 * it if the API stops halfway. A handler that fails, or a payload that isn't JSON, is logged
 * and acknowledged with an error code: the broker doesn't retry it. Messages are handled one
 * at a time, in order, so handlers must be quick, and must not await `publish` or
 * `subscribe`: mqtt.js won't read the broker's reply until the handler returns (it would
 * hang until keepalive drops the connection, and the message would come back).
 *
 * Features subscribe in their onModuleInit; the connection opens afterwards, on application
 * bootstrap, so messages the broker kept for the API while it was down find their handlers.
 */
@Injectable()
export class MqttConnection implements OnApplicationBootstrap, OnModuleDestroy {
  private readonly logger = new Logger(MqttConnection.name);
  private readonly subscriptions: {
    filter: string;
    handler: MqttMessageHandler;
  }[] = [];
  private client: MqttClient | null = null;
  private lastError: string | null = null;

  constructor(
    @Inject(MQTT_OPTIONS) private readonly options: MqttOptions | null,
  ) {}

  get enabled(): boolean {
    return this.options !== null;
  }

  get connected(): boolean {
    return this.client?.connected ?? false;
  }

  onApplicationBootstrap(): void {
    if (!this.options) {
      this.logger.log('MQTT_URL is not set: running without the device link');
      return;
    }
    const { url, ca, cert, key, clientId, sessionExpirySeconds } = this.options;
    // Doesn't wait for the broker: the API starts anyway and the client keeps retrying.
    this.client = connect(url, {
      ca,
      cert,
      key,
      clientId,
      protocolVersion: 5,
      clean: false,
      properties: { sessionExpiryInterval: sessionExpirySeconds },
      reconnectPeriod: 5_000,
      // Also retry when the broker refuses the connection (mqtt.js gives up otherwise).
      reconnectOnConnackError: true,
      customHandleAcks: (topic, message, _packet, done) => {
        void this.dispatch(topic, message).then((code) => done(code));
      },
    });
    this.client.on('connect', () => {
      this.lastError = null;
      this.logger.log(`Connected to the MQTT broker at ${url}`);
    });
    this.client.on('offline', () =>
      this.logger.warn('Disconnected from the MQTT broker, retrying'),
    );
    // While the broker is down every retry fails the same way: log it once.
    this.client.on('error', (error: Error & { code?: string | number }) => {
      // A refused TCP connection arrives as an AggregateError with no message, only a code.
      const reason = error.message || String(error.code ?? error.name);
      if (reason === this.lastError) return;
      this.lastError = reason;
      this.logger.warn(`MQTT: ${reason}`);
    });
    // QoS 1 messages go through customHandleAcks; only QoS 0 ones arrive here unhandled.
    this.client.on('message', (topic, message, packet: IPublishPacket) => {
      if (packet.qos === 0) void this.dispatch(topic, message);
    });
    // Sent once connected; on reconnects the session (or mqtt.js) keeps them. Each failed
    // attempt rejects the pending subscribe, but mqtt.js keeps it queued and sends it on
    // connect: just log it, an unhandled rejection would crash the API.
    for (const { filter } of this.subscriptions) {
      this.client
        .subscribeAsync(filter, { qos: 1 })
        .catch((error: Error) =>
          this.logger.debug(
            `Subscription to ${filter} pending: ${error.message}`,
          ),
        );
    }
  }

  async onModuleDestroy(): Promise<void> {
    // Forced: a graceful end waits for every pending publish to be acknowledged, which never
    // happens while the broker is down. A message being handled isn't acknowledged, so the
    // broker delivers it again on the next start.
    await this.client?.endAsync(true);
    this.client = null;
  }

  /** Publishes a JSON payload with QoS 1; while offline it's sent on reconnect. */
  async publish(topic: string, payload: object): Promise<void> {
    if (!this.client) throw new MqttUnavailableError();
    await this.client.publishAsync(topic, JSON.stringify(payload), { qos: 1 });
  }

  /**
   * Handles every message on topics matching the filter. Call it from onModuleInit, before
   * the connection opens. Without a broker, it never receives anything.
   */
  async subscribe(filter: string, handler: MqttMessageHandler): Promise<void> {
    this.subscriptions.push({ filter, handler });
    await this.client?.subscribeAsync(filter, { qos: 1 });
  }

  private async dispatch(topic: string, message: Buffer): Promise<number> {
    let payload: unknown;
    try {
      payload = JSON.parse(message.toString('utf8'));
    } catch {
      this.logger.warn(`Dropped a message on ${topic}: not JSON`);
      return UNSPECIFIED_ERROR;
    }

    let code = SUCCESS;
    for (const { filter, handler } of this.subscriptions) {
      if (!topicMatches(filter, topic)) continue;
      try {
        await handler(topic, payload);
      } catch (error) {
        // The topic only: payloads may carry data that doesn't belong in logs.
        this.logger.error(
          `Handler for ${filter} failed on ${topic}`,
          error instanceof Error ? error.stack : String(error),
        );
        code = UNSPECIFIED_ERROR;
      }
    }
    return code;
  }
}
