import {
  DAYS_OF_WEEK,
  validateScheduleRule,
  type DayOfWeek,
  type ScheduleRule,
} from '../../access/domain/schedule.js';

/**
 * Human-friendly schedule input: a day plus "HH:mm" start and end, as the CMS and the app
 * send it. Stored as minutes since local midnight (ADR-0005).
 */
export interface ScheduleWindow {
  dayOfWeek: DayOfWeek;
  /** "HH:mm", 00:00–23:59. */
  start: string;
  /** "HH:mm", 00:00–24:00. Earlier than or equal to start means it ends the next day. */
  end: string;
}

const TIME = /^([01]\d|2[0-3]):([0-5]\d)$|^24:00$/;
const MINUTES_PER_DAY = 1440;

export function parseTime(time: string): number | null {
  if (!TIME.test(time)) return null;
  const [hours, minutes] = time.split(':').map(Number);
  return hours * 60 + minutes;
}

export function formatTime(minutes: number): string {
  const hours = Math.floor(minutes / 60);
  return `${String(hours).padStart(2, '0')}:${String(minutes % 60).padStart(2, '0')}`;
}

function nextDay(day: DayOfWeek): DayOfWeek {
  return DAYS_OF_WEEK[(DAYS_OF_WEEK.indexOf(day) + 1) % DAYS_OF_WEEK.length];
}

/**
 * Converts windows to rules. A window crossing midnight (e.g. Friday 22:00–06:00) becomes
 * two rules: Friday 22:00–24:00 and Saturday 00:00–06:00.
 * Returns the rules, or a description of the first invalid window.
 */
export function windowsToRules(
  windows: readonly ScheduleWindow[],
): { rules: ScheduleRule[] } | { error: string } {
  const rules: ScheduleRule[] = [];

  for (const [index, window] of windows.entries()) {
    const label = `schedule[${index}]`;
    if (!DAYS_OF_WEEK.includes(window.dayOfWeek)) {
      return { error: `${label}: unknown day "${window.dayOfWeek}"` };
    }
    const start = parseTime(window.start);
    const end = parseTime(window.end);
    if (start === null || start === MINUTES_PER_DAY) {
      return {
        error: `${label}: start must be a time between 00:00 and 23:59`,
      };
    }
    if (end === null) {
      return { error: `${label}: end must be a time between 00:00 and 24:00` };
    }
    if (start === end) {
      return { error: `${label}: start and end can't be the same time` };
    }

    if (end > start) {
      rules.push({
        dayOfWeek: window.dayOfWeek,
        startMinute: start,
        endMinute: end,
      });
    } else {
      rules.push({
        dayOfWeek: window.dayOfWeek,
        startMinute: start,
        endMinute: MINUTES_PER_DAY,
      });
      if (end > 0) {
        rules.push({
          dayOfWeek: nextDay(window.dayOfWeek),
          startMinute: 0,
          endMinute: end,
        });
      }
    }
  }

  for (const rule of rules) {
    const problem = validateScheduleRule(rule);
    if (problem) return { error: problem };
  }
  return { rules };
}

/** Rules back to windows, one per stored rule (an overnight window shows as two). */
export function rulesToWindows(
  rules: readonly ScheduleRule[],
): ScheduleWindow[] {
  return [...rules]
    .sort(
      (a, b) =>
        DAYS_OF_WEEK.indexOf(a.dayOfWeek) - DAYS_OF_WEEK.indexOf(b.dayOfWeek) ||
        a.startMinute - b.startMinute,
    )
    .map((rule) => ({
      dayOfWeek: rule.dayOfWeek,
      start: formatTime(rule.startMinute),
      end: formatTime(rule.endMinute),
    }));
}
