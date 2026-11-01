import { OnModuleDestroy } from '@nestjs/common';
import { PendingOpenings } from '../application/ports/pending-openings.js';
import type { OpeningReply } from '../domain/opening-reply.js';
import { LocalWaiters } from './local-waiters.js';

/**
 * PendingOpenings within one process, for when REDIS_URL is unset: it only works with a
 * single API instance, since a reply reaching another instance never gets here.
 */
export class InMemoryPendingOpenings
  extends PendingOpenings
  implements OnModuleDestroy
{
  private readonly waiters = new LocalWaiters();

  waitFor(
    eventId: string,
    timeoutMs: number,
  ): Promise<OpeningReply | 'timeout'> {
    return this.waiters.wait(eventId, timeoutMs);
  }

  resolve(eventId: string, reply: OpeningReply): Promise<void> {
    this.waiters.settle(eventId, reply);
    return Promise.resolve();
  }

  onModuleDestroy(): void {
    this.waiters.settleAllAsTimeout();
  }
}
