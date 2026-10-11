import { describe, expect, it } from 'vitest';
import {
  crossesMidnight,
  emptyWeek,
  newRange,
  scheduleProblem,
  scheduledDays,
  toWeek,
  toWindows,
  type ScheduleWindow,
} from './schedule';

const windows: ScheduleWindow[] = [
  { dayOfWeek: 'monday', start: '08:00', end: '12:00' },
  { dayOfWeek: 'monday', start: '14:00', end: '18:00' },
  // An overnight window as the API stores it: two halves.
  { dayOfWeek: 'friday', start: '22:00', end: '24:00' },
  { dayOfWeek: 'saturday', start: '00:00', end: '06:00' },
];

describe('toWeek / toWindows', () => {
  it('groups windows by day and shows the end of the day as 00:00', () => {
    const week = toWeek(windows);

    expect(week.monday.map(({ start, end }) => [start, end])).toEqual([
      ['08:00', '12:00'],
      ['14:00', '18:00'],
    ]);
    expect(week.friday[0]).toMatchObject({ start: '22:00', end: '00:00' });
    expect(week.sunday).toEqual([]);
  });

  it('round-trips what the API returned', () => {
    expect(toWindows(toWeek(windows))).toEqual(windows);
  });

  it('sends an overnight range as one window, which the API splits', () => {
    const week = emptyWeek();
    week.friday.push(newRange('22:00', '06:00'));

    expect(toWindows(week)).toEqual([
      { dayOfWeek: 'friday', start: '22:00', end: '06:00' },
    ]);
  });
});

describe('scheduleProblem', () => {
  const weekWith = (...ranges: [string, string][]) => {
    const week = emptyWeek();
    week.monday = ranges.map(([start, end]) => newRange(start, end));
    return week;
  };

  it('accepts ordinary, overnight and whole-day ranges', () => {
    expect(scheduleProblem(weekWith(['08:00', '17:00']))).toBeNull();
    expect(scheduleProblem(weekWith(['22:00', '06:00']))).toBeNull();
    expect(scheduleProblem(weekWith(['00:00', '00:00']))).toBeNull();
  });

  it('rejects an empty week, which the API would read as "at any time"', () => {
    expect(scheduleProblem(emptyWeek())).toBe('empty');
  });

  it('rejects unfinished and zero-length ranges', () => {
    expect(scheduleProblem(weekWith(['08:00', '']))).toBe('incomplete');
    expect(scheduleProblem(weekWith(['09:00', '09:00']))).toBe('same_time');
  });

  it('rejects more ranges than the API takes', () => {
    const ranges = Array.from(
      { length: 51 },
      () => ['08:00', '09:00'] as [string, string],
    );
    expect(scheduleProblem(weekWith(...ranges))).toBe('too_many');
  });
});

describe('crossesMidnight', () => {
  it('is true only when the end comes before the start', () => {
    expect(crossesMidnight(newRange('22:00', '06:00'))).toBe(true);
    expect(crossesMidnight(newRange('22:00', '00:00'))).toBe(false);
    expect(crossesMidnight(newRange('08:00', '17:00'))).toBe(false);
  });
});

describe('scheduledDays', () => {
  it('counts the days with access', () => {
    expect(scheduledDays(windows)).toBe(3);
  });
});
