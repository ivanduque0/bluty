import { randomUUID } from 'node:crypto';
import { Redis } from 'ioredis';
import { pendingOpeningsContract } from '../src/remote-opening/application/testing/pending-openings-contract.js';
import { RedisPendingOpenings } from '../src/remote-opening/infrastructure/redis-pending-openings.js';

// Runs against the local Redis (docker compose up -d redis).
const REDIS_URL = 'redis://localhost:6379';
// Not the API's own channel, so a running API never sees these tests' replies.
const CHANNEL = `bluty:opening-replies:e2e-${process.pid}`;

describe('RedisPendingOpenings (against the local Redis)', () => {
  const opened: RedisPendingOpenings[] = [];

  afterEach(async () => {
    await Promise.all(opened.splice(0).map((p) => p.onModuleDestroy()));
  });

  /** Starts an adapter as the API does on init, and waits until it listens for replies. */
  async function start(): Promise<RedisPendingOpenings> {
    const pending = new RedisPendingOpenings(REDIS_URL, CHANNEL);
    opened.push(pending);
    pending.onModuleInit();
    await vi.waitFor(() => expect(pending.listening).toBe(true), {
      timeout: 5_000,
    });
    return pending;
  }

  pendingOpeningsContract(start);

  it('hands a reply resolved on another API instance', async () => {
    const waitingInstance = await start();
    const replyingInstance = await start();
    const eventId = randomUUID();

    const waiting = waitingInstance.waitFor(eventId, 2_000);
    await replyingInstance.resolve(eventId, {
      result: 'failed',
      reason: 'actuator_rejected',
    });

    await expect(waiting).resolves.toEqual({
      result: 'failed',
      reason: 'actuator_rejected',
    });
  });

  it('ignores messages on the channel that are not replies', async () => {
    const pending = await start();
    const eventId = randomUUID();
    const waiting = pending.waitFor(eventId, 2_000);

    const publisher = new Redis(REDIS_URL);
    try {
      await publisher.publish(CHANNEL, 'not json');
      await publisher.publish(CHANNEL, JSON.stringify({ eventId }));
      await publisher.publish(
        CHANNEL,
        JSON.stringify({ eventId, reply: { result: 'denied' } }),
      );
      // Then a valid one: the waiter is still there, the API didn't crash on the others.
      await publisher.publish(
        CHANNEL,
        JSON.stringify({ eventId, reply: { result: 'granted' } }),
      );
    } finally {
      publisher.disconnect();
    }

    await expect(waiting).resolves.toEqual({ result: 'granted' });
  });

  it('times out every waiter when the API shuts down', async () => {
    const pending = await start();
    const waiting = pending.waitFor(randomUUID(), 60_000);

    await pending.onModuleDestroy();

    await expect(waiting).resolves.toBe('timeout');
  });

  it("doesn't throw when Redis is unreachable, and still serves this instance's waiters", async () => {
    // Nothing listens on port 1: every connection attempt fails.
    const pending = new RedisPendingOpenings('redis://localhost:1', CHANNEL);
    opened.push(pending);
    pending.onModuleInit();
    const eventId = randomUUID();
    const waiting = pending.waitFor(eventId, 2_000);

    await expect(
      pending.resolve(randomUUID(), { result: 'granted' }),
    ).resolves.toBeUndefined();
    await expect(
      pending.resolve(eventId, { result: 'granted' }),
    ).resolves.toBeUndefined();
    await expect(waiting).resolves.toEqual({ result: 'granted' });
    expect(pending.listening).toBe(false);
  });
});
