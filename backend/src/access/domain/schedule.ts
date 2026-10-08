export const DAYS_OF_WEEK = [
  'monday',
  'tuesday',
  'wednesday',
  'thursday',
  'friday',
  'saturday',
  'sunday',
] as const;

export type DayOfWeek = (typeof DAYS_OF_WEEK)[number];

/**
 * Weekly time window in the contract's local time.
 * `startMinute` in [0, 1439], `endMinute` in [1, 1440], `endMinute > startMinute`.
 * Overnight ranges (e.g. 22:00–06:00) are stored as two rules.
 */
export interface ScheduleRule {
  dayOfWeek: DayOfWeek;
  startMinute: number;
  endMinute: number;
}

export interface LocalTime {
  dayOfWeek: DayOfWeek;
  /** Minutes since local midnight, [0, 1439]. */
  minuteOfDay: number;
}

const DAY_BY_SHORT_NAME: Record<string, DayOfWeek> = {
  Mon: 'monday',
  Tue: 'tuesday',
  Wed: 'wednesday',
  Thu: 'thursday',
  Fri: 'friday',
  Sat: 'saturday',
  Sun: 'sunday',
};

const formatters = new Map<string, Intl.DateTimeFormat>();

function formatterFor(timeZone: string): Intl.DateTimeFormat {
  let formatter = formatters.get(timeZone);
  if (!formatter) {
    // Throws RangeError for unknown time zones, which is what we want.
    formatter = new Intl.DateTimeFormat('en-US', {
      timeZone,
      weekday: 'short',
      hour: '2-digit',
      minute: '2-digit',
      hourCycle: 'h23',
    });
    formatters.set(timeZone, formatter);
  }
  return formatter;
}

/** Converts an instant to day of week + minute of day in the given IANA time zone. */
export function toLocalTime(instant: Date, timeZone: string): LocalTime {
  const parts = formatterFor(timeZone).formatToParts(instant);
  const value = (type: Intl.DateTimeFormatPartTypes) =>
    parts.find((part) => part.type === type)?.value ?? '';

  return {
    dayOfWeek: DAY_BY_SHORT_NAME[value('weekday')],
    minuteOfDay: Number(value('hour')) * 60 + Number(value('minute')),
  };
}

/** True when any rule covers the given local time. End of range is exclusive. */
export function matchesSchedule(
  rules: readonly ScheduleRule[],
  time: LocalTime,
): boolean {
  return rules.some(
    (rule) =>
      rule.dayOfWeek === time.dayOfWeek &&
      rule.startMinute <= time.minuteOfDay &&
      time.minuteOfDay < rule.endMinute,
  );
}

/** Returns a description of the problem, or null when the rule is valid. */
export function validateScheduleRule(rule: ScheduleRule): string | null {
  if (!DAYS_OF_WEEK.includes(rule.dayOfWeek)) {
    return `dayOfWeek must be one of: ${DAYS_OF_WEEK.join(', ')}`;
  }
  if (
    !Number.isInteger(rule.startMinute) ||
    rule.startMinute < 0 ||
    rule.startMinute > 1439
  ) {
    return 'startMinute must be between 0 and 1439';
  }
  if (
    !Number.isInteger(rule.endMinute) ||
    rule.endMinute < 1 ||
    rule.endMinute > 1440
  ) {
    return 'endMinute must be between 1 and 1440';
  }
  if (rule.endMinute <= rule.startMinute) {
    return 'endMinute must be greater than startMinute; split overnight ranges into two rules';
  }
  return null;
}
