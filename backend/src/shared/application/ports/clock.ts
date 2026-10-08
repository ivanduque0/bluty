/** Current time, injectable so use cases can be tested at a fixed instant. */
export abstract class Clock {
  abstract now(): Date;
}
