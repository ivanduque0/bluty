import {
  matchesSchedule,
  toLocalTime,
  validateScheduleRule,
  type DayOfWeek,
  type ScheduleRule,
} from './schedule.js';

const hm = (hours: number, minutes = 0) => hours * 60 + minutes;

describe('toLocalTime', () => {
  it('converts an instant to day of week and minute of day in the given time zone', () => {
    // 2026-10-05 is a Monday.
    expect(
      toLocalTime(new Date('2026-10-05T15:00:00Z'), 'America/Bogota'),
    ).toEqual({
      dayOfWeek: 'monday',
      minuteOfDay: hm(10),
    });
  });

  it('uses the contract time zone, not UTC, to decide the day', () => {
    const instant = new Date('2026-10-06T03:30:00Z'); // Tuesday in UTC

    expect(toLocalTime(instant, 'America/Bogota')).toEqual({
      dayOfWeek: 'monday', // still Monday 22:30 in Bogotá
      minuteOfDay: hm(22, 30),
    });
    expect(toLocalTime(instant, 'Europe/Dublin')).toEqual({
      dayOfWeek: 'tuesday',
      minuteOfDay: hm(4, 30),
    });
  });

  it('follows daylight saving time changes', () => {
    // Europe/Dublin moves from UTC+0 to UTC+1 at 2026-03-29 01:00 UTC.
    expect(
      toLocalTime(new Date('2026-03-29T00:30:00Z'), 'Europe/Dublin'),
    ).toEqual({
      dayOfWeek: 'sunday',
      minuteOfDay: hm(0, 30),
    });
    expect(
      toLocalTime(new Date('2026-03-29T01:30:00Z'), 'Europe/Dublin'),
    ).toEqual({
      dayOfWeek: 'sunday',
      minuteOfDay: hm(2, 30),
    });
  });

  it('reports midnight as minute 0', () => {
    expect(
      toLocalTime(new Date('2026-10-05T05:00:00Z'), 'America/Bogota'),
    ).toEqual({
      dayOfWeek: 'monday',
      minuteOfDay: 0,
    });
  });

  it('rejects unknown time zones', () => {
    expect(() => toLocalTime(new Date(), 'Mars/Olympus_Mons')).toThrow(
      RangeError,
    );
  });
});

describe('matchesSchedule', () => {
  const weekdays: DayOfWeek[] = [
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
  ];
  const weekdaysNineToFive: ScheduleRule[] = weekdays.map((dayOfWeek) => ({
    dayOfWeek,
    startMinute: hm(9),
    endMinute: hm(17),
  }));

  it('matches inside a rule', () => {
    expect(
      matchesSchedule(weekdaysNineToFive, {
        dayOfWeek: 'wednesday',
        minuteOfDay: hm(12),
      }),
    ).toBe(true);
  });

  it('includes the start minute and excludes the end minute', () => {
    const at = (minuteOfDay: number) =>
      matchesSchedule(weekdaysNineToFive, {
        dayOfWeek: 'monday',
        minuteOfDay,
      });

    expect(at(hm(9))).toBe(true);
    expect(at(hm(16, 59))).toBe(true);
    expect(at(hm(17))).toBe(false);
  });

  it('does not match on a day without rules', () => {
    expect(
      matchesSchedule(weekdaysNineToFive, {
        dayOfWeek: 'saturday',
        minuteOfDay: hm(12),
      }),
    ).toBe(false);
  });

  it('supports several windows on the same day', () => {
    const splitShift: ScheduleRule[] = [
      { dayOfWeek: 'monday', startMinute: hm(8), endMinute: hm(12) },
      { dayOfWeek: 'monday', startMinute: hm(14), endMinute: hm(18) },
    ];
    const at = (minuteOfDay: number) =>
      matchesSchedule(splitShift, { dayOfWeek: 'monday', minuteOfDay });

    expect(at(hm(10))).toBe(true);
    expect(at(hm(13))).toBe(false);
    expect(at(hm(15))).toBe(true);
  });

  it('supports overnight ranges split into two rules', () => {
    // Friday 22:00 → Saturday 06:00
    const nightShift: ScheduleRule[] = [
      { dayOfWeek: 'friday', startMinute: hm(22), endMinute: 1440 },
      { dayOfWeek: 'saturday', startMinute: 0, endMinute: hm(6) },
    ];
    const at = (dayOfWeek: DayOfWeek, minuteOfDay: number) =>
      matchesSchedule(nightShift, { dayOfWeek, minuteOfDay });

    expect(at('friday', hm(23, 59))).toBe(true);
    expect(at('saturday', 0)).toBe(true);
    expect(at('saturday', hm(6))).toBe(false);
    expect(at('friday', hm(21, 59))).toBe(false);
  });

  it('never matches an empty rule set', () => {
    expect(
      matchesSchedule([], { dayOfWeek: 'monday', minuteOfDay: hm(12) }),
    ).toBe(false);
  });
});

describe('validateScheduleRule', () => {
  it('accepts a valid rule, including one ending at midnight', () => {
    expect(
      validateScheduleRule({
        dayOfWeek: 'monday',
        startMinute: hm(9),
        endMinute: hm(17),
      }),
    ).toBeNull();
    expect(
      validateScheduleRule({
        dayOfWeek: 'sunday',
        startMinute: hm(22),
        endMinute: 1440,
      }),
    ).toBeNull();
  });

  it.each([
    [{ dayOfWeek: 'lunes', startMinute: 0, endMinute: 60 }, /dayOfWeek/],
    [{ dayOfWeek: 'always', startMinute: 0, endMinute: 60 }, /dayOfWeek/],
    [{ dayOfWeek: 0, startMinute: 0, endMinute: 60 }, /dayOfWeek/],
    [{ dayOfWeek: 'monday', startMinute: -1, endMinute: 60 }, /startMinute/],
    [
      { dayOfWeek: 'monday', startMinute: 1440, endMinute: 1441 },
      /startMinute/,
    ],
    [
      { dayOfWeek: 'monday', startMinute: 0, endMinute: 1441 },
      /endMinute must be between/,
    ],
    [
      { dayOfWeek: 'monday', startMinute: 600, endMinute: 600 },
      /greater than startMinute/,
    ],
    [
      { dayOfWeek: 'monday', startMinute: hm(22), endMinute: hm(6) },
      /split overnight/,
    ],
    [{ dayOfWeek: 'monday', startMinute: 0.5, endMinute: 60 }, /startMinute/],
  ])('rejects %o', (rule, message) => {
    expect(validateScheduleRule(rule as unknown as ScheduleRule)).toMatch(
      message,
    );
  });
});
