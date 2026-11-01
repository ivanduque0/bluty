import { randomUUID } from 'node:crypto';
import { expect, it } from 'vitest';
import type { PendingOpenings } from '../ports/pending-openings.js';

/** Long enough for a reply to make a round trip through Redis, short enough for a test. */
const WAIT_MS = 2_000;
const SHORT_WAIT_MS = 100;

/**
 * The behaviour every PendingOpenings adapter shares. `create` returns a started adapter;
 * the caller closes it after each test.
 */
export function pendingOpeningsContract(
  create: () => Promise<PendingOpenings>,
): void {
  it('hands the reply to the waiter', async () => {
    const pending = await create();
    const eventId = randomUUID();

    const waiting = pending.waitFor(eventId, WAIT_MS);
    await pending.resolve(eventId, { result: 'granted' });

    await expect(waiting).resolves.toEqual({ result: 'granted' });
  });

  it('hands a failure with its reason', async () => {
    const pending = await create();
    const eventId = randomUUID();

    const waiting = pending.waitFor(eventId, WAIT_MS);
    await pending.resolve(eventId, {
      result: 'failed',
      reason: 'actuator_unreachable',
    });

    await expect(waiting).resolves.toEqual({
      result: 'failed',
      reason: 'actuator_unreachable',
    });
  });

  it('times out when no reply comes', async () => {
    const pending = await create();

    await expect(pending.waitFor(randomUUID(), SHORT_WAIT_MS)).resolves.toBe(
      'timeout',
    );
  });

  it('drops a reply nobody waits for, also for a later waiter', async () => {
    const pending = await create();
    const eventId = randomUUID();

    await expect(
      pending.resolve(eventId, { result: 'granted' }),
    ).resolves.toBeUndefined();
    // Lets a reply still travelling through Redis arrive: it must not be kept for later.
    await new Promise((done) => setTimeout(done, SHORT_WAIT_MS));

    await expect(pending.waitFor(eventId, SHORT_WAIT_MS)).resolves.toBe(
      'timeout',
    );
  });

  it('keeps the first reply when the same opening is resolved twice', async () => {
    const pending = await create();
    const eventId = randomUUID();

    const waiting = pending.waitFor(eventId, WAIT_MS);
    await pending.resolve(eventId, { result: 'granted' });
    await pending.resolve(eventId, {
      result: 'failed',
      reason: 'actuator_rejected',
    });

    await expect(waiting).resolves.toEqual({ result: 'granted' });
  });

  it('ignores a reply that arrives after the timeout', async () => {
    const pending = await create();
    const eventId = randomUUID();

    await expect(pending.waitFor(eventId, SHORT_WAIT_MS)).resolves.toBe(
      'timeout',
    );
    await expect(
      pending.resolve(eventId, { result: 'granted' }),
    ).resolves.toBeUndefined();
  });

  it('keeps waiters for different openings apart', async () => {
    const pending = await create();
    const first = randomUUID();
    const second = randomUUID();

    const waitingFirst = pending.waitFor(first, WAIT_MS);
    const waitingSecond = pending.waitFor(second, WAIT_MS);
    await pending.resolve(second, {
      result: 'failed',
      reason: 'actuator_unreachable',
    });
    await pending.resolve(first, { result: 'granted' });

    await expect(waitingFirst).resolves.toEqual({ result: 'granted' });
    await expect(waitingSecond).resolves.toEqual({
      result: 'failed',
      reason: 'actuator_unreachable',
    });
  });
}
