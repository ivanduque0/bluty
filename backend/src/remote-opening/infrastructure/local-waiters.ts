import type { OpeningReply } from '../domain/opening-reply.js';

type Outcome = OpeningReply | 'timeout';
type Settle = (outcome: Outcome) => void;

/**
 * The openings this API instance waits for. Each waiter settles exactly once: with the first
 * reply, on its timeout or on shutdown, whichever comes first; later replies find nothing.
 */
export class LocalWaiters {
  private readonly waiters = new Map<string, Set<Settle>>();

  wait(eventId: string, timeoutMs: number): Promise<Outcome> {
    return new Promise((resolve) => {
      const settle: Settle = (outcome) => {
        clearTimeout(timer);
        this.remove(eventId, settle);
        resolve(outcome);
      };
      const timer = setTimeout(() => settle('timeout'), timeoutMs);
      // A retried request may wait for the same opening: every waiter gets the reply.
      const forEvent = this.waiters.get(eventId) ?? new Set<Settle>();
      forEvent.add(settle);
      this.waiters.set(eventId, forEvent);
    });
  }

  /** Settles every waiter for the opening; nothing happens when there's none. */
  settle(eventId: string, reply: OpeningReply): void {
    // Each settle removes itself: deleting the current entry is safe while iterating.
    for (const settle of this.waiters.get(eventId) ?? []) settle(reply);
  }

  /** Times out every waiter, so no request hangs when the API shuts down. */
  settleAllAsTimeout(): void {
    for (const forEvent of this.waiters.values()) {
      for (const settle of forEvent) settle('timeout');
    }
  }

  private remove(eventId: string, settle: Settle): void {
    const forEvent = this.waiters.get(eventId);
    forEvent?.delete(settle);
    if (forEvent?.size === 0) this.waiters.delete(eventId);
  }
}
