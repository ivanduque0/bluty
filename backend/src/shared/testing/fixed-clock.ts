import { Clock } from '../application/ports/clock.js';

/** Test clock: returns a fixed instant that tests can move forward. */
export class FixedClock extends Clock {
  constructor(private current: Date = new Date('2026-10-08T12:00:00Z')) {
    super();
  }

  now(): Date {
    return new Date(this.current);
  }

  advanceBy(milliseconds: number): void {
    this.current = new Date(this.current.getTime() + milliseconds);
  }
}
