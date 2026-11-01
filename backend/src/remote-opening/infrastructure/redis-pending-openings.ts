import { Logger, OnModuleDestroy, OnModuleInit } from '@nestjs/common';
import { Redis } from 'ioredis';
import { PendingOpenings } from '../application/ports/pending-openings.js';
import {
  parseOpeningReply,
  type OpeningReply,
} from '../domain/opening-reply.js';
import { LocalWaiters } from './local-waiters.js';

/** Every API instance listens here; only the one holding the waiter does something. */
export const OPENING_REPLIES_CHANNEL = 'bluty:opening-replies';

/** A reply is useless after the opening's 15 s: no point waiting long for Redis. */
const PUBLISH_TIMEOUT_MS = 2_000;

/**
 * PendingOpenings across API instances: each instance keeps its own waiters, and a reply is
 * published on one Redis channel that every instance subscribes to. Two connections, since
 * a subscribed Redis connection can't publish.
 *
 * Redis being down never stops the API or throws into callers: the connections retry on
 * their own, a reply that can't be published is logged and lost (the request times out), and
 * a reply for a waiter on this same instance is handed over directly, without Redis.
 */
export class RedisPendingOpenings
  extends PendingOpenings
  implements OnModuleInit, OnModuleDestroy
{
  private readonly logger = new Logger(RedisPendingOpenings.name);
  private readonly waiters = new LocalWaiters();
  private subscriber: Redis | null = null;
  private publisher: Redis | null = null;
  private subscribed = false;
  private lastError: string | null = null;

  constructor(
    private readonly url: string,
    private readonly channel = OPENING_REPLIES_CHANNEL,
  ) {
    super();
  }

  /** Whether replies published by other instances reach this one. */
  get listening(): boolean {
    return this.subscribed && this.subscriber?.status === 'ready';
  }

  onModuleInit(): void {
    // Neither waits for Redis: the API starts anyway and the clients keep retrying.
    this.subscriber = this.connect({
      // Keeps the subscription queued until Redis answers, however long it takes; once
      // subscribed, ioredis subscribes again on every reconnect.
      maxRetriesPerRequest: null,
    });
    this.publisher = this.connect({
      // Fails at once while disconnected, instead of holding the caller.
      enableOfflineQueue: false,
      commandTimeout: PUBLISH_TIMEOUT_MS,
    });
    this.subscriber.on('message', (_channel: string, message: string) =>
      this.onMessage(message),
    );
    this.subscriber
      .subscribe(this.channel)
      .then(() => {
        this.subscribed = true;
      })
      .catch((error: Error) => {
        // Also rejected when the API shuts down before Redis answered: nothing to report.
        if (this.subscriber) {
          this.logger.warn(`Redis subscription failed: ${error.message}`);
        }
      });
  }

  onModuleDestroy(): void {
    this.waiters.settleAllAsTimeout();
    // Not quit(): it waits for Redis, which may be down. Pending publishes are rejected
    // and logged by resolve().
    this.subscriber?.disconnect();
    this.publisher?.disconnect();
    this.subscriber = null;
    this.publisher = null;
    this.subscribed = false;
  }

  waitFor(
    eventId: string,
    timeoutMs: number,
  ): Promise<OpeningReply | 'timeout'> {
    return this.waiters.wait(eventId, timeoutMs);
  }

  async resolve(eventId: string, reply: OpeningReply): Promise<void> {
    this.waiters.settle(eventId, reply);
    // Published anyway: another instance may wait for the same opening (a retried request).
    try {
      if (!this.publisher) throw new Error('not connected');
      await this.publisher.publish(
        this.channel,
        JSON.stringify({ eventId, reply }),
      );
    } catch (error) {
      this.logger.warn(
        `Couldn't publish the reply to opening ${eventId}: ${errorReason(error)}`,
      );
    }
  }

  private connect(options: {
    maxRetriesPerRequest?: null;
    enableOfflineQueue?: boolean;
    commandTimeout?: number;
  }): Redis {
    const client = new Redis(this.url, options);
    client.on('ready', () => {
      this.lastError = null;
    });
    // While Redis is down every retry fails the same way: log it once. Without a listener
    // ioredis prints each one itself.
    client.on('error', (error: unknown) => {
      const reason = errorReason(error);
      if (reason === this.lastError) return;
      this.lastError = reason;
      this.logger.warn(`Redis: ${reason}`);
    });
    return client;
  }

  private onMessage(message: string): void {
    let parsed: unknown;
    try {
      parsed = JSON.parse(message);
    } catch {
      parsed = null;
    }
    const { eventId, reply } = (parsed ?? {}) as Record<string, unknown>;
    const openingReply = parseOpeningReply(reply);
    if (typeof eventId !== 'string' || !openingReply) {
      this.logger.warn(`Ignored a message on ${this.channel}: not a reply`);
      return;
    }
    this.waiters.settle(eventId, openingReply);
  }
}

/** A refused connection arrives as an AggregateError with no message, only a code. */
function errorReason(error: unknown): string {
  if (!(error instanceof Error)) return String(error);
  const { code } = error as Error & { code?: string | number };
  return error.message || String(code ?? error.name);
}
