import type { components } from '@/lib/api/schema';

export type ScheduleWindow = components['schemas']['ScheduleWindowDto'];
export type Day = ScheduleWindow['dayOfWeek'];

export const DAYS: Day[] = [
  'monday',
  'tuesday',
  'wednesday',
  'thursday',
  'friday',
  'saturday',
  'sunday',
];

/** The API allows up to 50 windows per member. */
export const MAX_RANGES = 50;

/**
 * A time range in the editor, as `<input type="time">` values ("HH:mm"). An end of
 * "00:00" means midnight (the API's "24:00", which a time input can't show); an end
 * earlier than the start runs into the next day.
 */
export interface TimeRange {
  /** Stable React key: ranges are added and removed in place. */
  id: string;
  start: string;
  end: string;
}

export type WeekRanges = Record<Day, TimeRange[]>;

let nextId = 0;
export const newRange = (start = '08:00', end = '17:00'): TimeRange => ({
  id: `range-${nextId++}`,
  start,
  end,
});

export function emptyWeek(): WeekRanges {
  return Object.fromEntries(
    DAYS.map((day) => [day, []]),
  ) as unknown as WeekRanges;
}

/** The API's windows, grouped by day for the editor. */
export function toWeek(windows: ScheduleWindow[]): WeekRanges {
  const week = emptyWeek();
  for (const window of windows) {
    week[window.dayOfWeek].push(
      newRange(window.start, window.end === '24:00' ? '00:00' : window.end),
    );
  }
  return week;
}

/** The editor's ranges as API windows, in day order. */
export function toWindows(week: WeekRanges): ScheduleWindow[] {
  return DAYS.flatMap((day) =>
    week[day].map((range) => ({
      dayOfWeek: day,
      start: range.start,
      // Midnight as an end is the end of the day.
      end: range.end === '00:00' ? '24:00' : range.end,
    })),
  );
}

export type ScheduleProblem = 'empty' | 'too_many' | 'incomplete' | 'same_time';

/**
 * Why the week can't be saved as a schedule, or null when it can. A range from 00:00
 * to 00:00 is the whole day, so start and end may only match there.
 */
export function scheduleProblem(week: WeekRanges): ScheduleProblem | null {
  const ranges = DAYS.flatMap((day) => week[day]);
  // No ranges would mean "at any time" to the API, the opposite of what was chosen.
  if (ranges.length === 0) return 'empty';
  if (ranges.length > MAX_RANGES) return 'too_many';
  if (ranges.some((range) => !range.start || !range.end)) return 'incomplete';
  if (
    ranges.some((range) => range.start === range.end && range.start !== '00:00')
  ) {
    return 'same_time';
  }
  return null;
}

/** Whether a range runs past midnight into the next day. */
export const crossesMidnight = (range: TimeRange) =>
  range.end !== '00:00' && range.end < range.start;

/** Days with at least one range, for a short summary in the members table. */
export const scheduledDays = (windows: ScheduleWindow[]) =>
  new Set(windows.map((window) => window.dayOfWeek)).size;
