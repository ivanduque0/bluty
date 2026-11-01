import { randomUUID } from 'node:crypto';
import { afterEach, describe, expect, it } from 'vitest';
import { pendingOpeningsContract } from '../application/testing/pending-openings-contract.js';
import { InMemoryPendingOpenings } from './in-memory-pending-openings.js';

describe('InMemoryPendingOpenings', () => {
  const opened: InMemoryPendingOpenings[] = [];

  afterEach(() => {
    opened.splice(0).forEach((pending) => pending.onModuleDestroy());
  });

  pendingOpeningsContract(() => {
    const pending = new InMemoryPendingOpenings();
    opened.push(pending);
    return Promise.resolve(pending);
  });

  it('times out every waiter when the API shuts down', async () => {
    const pending = new InMemoryPendingOpenings();
    const waiting = pending.waitFor(randomUUID(), 60_000);

    pending.onModuleDestroy();

    await expect(waiting).resolves.toBe('timeout');
  });
});
