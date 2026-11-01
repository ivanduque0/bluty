import { describe, expect, it } from 'vitest';
import { InMemoryPendingOpenings } from './infrastructure/in-memory-pending-openings.js';
import { RedisPendingOpenings } from './infrastructure/redis-pending-openings.js';
import { pendingOpeningsFor } from './remote-opening.module.js';

describe('pendingOpeningsFor', () => {
  it('waits through Redis when REDIS_URL is set', () => {
    // Not started: it only connects on module init.
    expect(pendingOpeningsFor('redis://localhost:6379')).toBeInstanceOf(
      RedisPendingOpenings,
    );
  });

  it('waits in memory when REDIS_URL is unset', () => {
    expect(pendingOpeningsFor(undefined)).toBeInstanceOf(
      InMemoryPendingOpenings,
    );
  });
});
