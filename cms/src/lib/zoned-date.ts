/**
 * Dates as a building lives them. The access log is filtered by whole days in the
 * contract's time zone, while the API takes UTC instants.
 */

/** Minutes the zone is ahead of UTC at that instant (negative for the Americas). */
function offsetMinutes(instant: Date, timeZone: string): number {
  const parts = Object.fromEntries(
    new Intl.DateTimeFormat('en-US', {
      timeZone,
      hourCycle: 'h23',
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit',
      second: '2-digit',
    })
      .formatToParts(instant)
      .map((part) => [part.type, part.value]),
  );
  const asUtc = Date.UTC(
    Number(parts.year),
    Number(parts.month) - 1,
    Number(parts.day),
    Number(parts.hour),
    Number(parts.minute),
    Number(parts.second),
  );
  return Math.round((asUtc - instant.getTime()) / 60_000);
}

/** The instant a day ("2026-10-11") starts in a time zone. */
export function startOfDay(day: string, timeZone: string): Date {
  const [year, month, date] = day.split('-').map(Number);
  const utcMidnight = Date.UTC(year!, month! - 1, date!);
  // Correct twice: the offset at midnight may differ from the guess around DST changes.
  let instant =
    utcMidnight - offsetMinutes(new Date(utcMidnight), timeZone) * 60_000;
  instant = utcMidnight - offsetMinutes(new Date(instant), timeZone) * 60_000;
  return new Date(instant);
}

/** The day after "2026-10-11", as "2026-10-12". */
export function nextDay(day: string): string {
  const [year, month, date] = day.split('-').map(Number);
  return new Date(Date.UTC(year!, month! - 1, date! + 1))
    .toISOString()
    .slice(0, 10);
}

/** Today in a time zone, as "2026-10-11". */
export function today(timeZone: string, now = new Date()): string {
  // en-CA formats dates as YYYY-MM-DD.
  return new Intl.DateTimeFormat('en-CA', { timeZone }).format(now);
}

/**
 * The API's [from, to) for whole days, inclusive of both: from the start of `fromDay`
 * to the start of the day after `toDay`.
 */
export function dayRange(
  timeZone: string,
  fromDay?: string,
  toDay?: string,
): { from?: string; to?: string } {
  return {
    from: fromDay ? startOfDay(fromDay, timeZone).toISOString() : undefined,
    to: toDay ? startOfDay(nextDay(toDay), timeZone).toISOString() : undefined,
  };
}

/** A "YYYY-MM-DD" that names a real day. */
export const isDay = (value: string | undefined): value is string =>
  !!value &&
  /^\d{4}-\d{2}-\d{2}$/.test(value) &&
  new Date(`${value}T00:00:00Z`).toISOString().startsWith(value);
