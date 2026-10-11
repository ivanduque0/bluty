import {
  formatTime,
  parseTime,
  rulesToWindows,
  windowsToRules,
} from './schedule-window.js';

describe('parseTime and formatTime', () => {
  it.each([
    ['00:00', 0],
    ['08:30', 510],
    ['23:59', 1439],
    ['24:00', 1440],
  ])('%s ↔ %i minutes', (time, minutes) => {
    expect(parseTime(time)).toBe(minutes);
    expect(formatTime(minutes)).toBe(time);
  });

  it.each(['8:30', '24:01', '25:00', '12:60', '', 'noon'])(
    'rejects %o',
    (time) => {
      expect(parseTime(time)).toBeNull();
    },
  );
});

describe('windowsToRules', () => {
  it('converts a normal window to minutes', () => {
    expect(
      windowsToRules([{ dayOfWeek: 'monday', start: '08:00', end: '17:00' }]),
    ).toEqual({
      rules: [{ dayOfWeek: 'monday', startMinute: 480, endMinute: 1020 }],
    });
  });

  it('accepts 24:00 as the end of the day', () => {
    expect(
      windowsToRules([{ dayOfWeek: 'sunday', start: '18:00', end: '24:00' }]),
    ).toEqual({
      rules: [{ dayOfWeek: 'sunday', startMinute: 1080, endMinute: 1440 }],
    });
  });

  it('splits a window crossing midnight into two days', () => {
    expect(
      windowsToRules([{ dayOfWeek: 'friday', start: '22:00', end: '06:00' }]),
    ).toEqual({
      rules: [
        { dayOfWeek: 'friday', startMinute: 1320, endMinute: 1440 },
        { dayOfWeek: 'saturday', startMinute: 0, endMinute: 360 },
      ],
    });
  });

  it('wraps Sunday night into Monday', () => {
    const result = windowsToRules([
      { dayOfWeek: 'sunday', start: '23:00', end: '01:00' },
    ]);

    expect(result).toEqual({
      rules: [
        { dayOfWeek: 'sunday', startMinute: 1380, endMinute: 1440 },
        { dayOfWeek: 'monday', startMinute: 0, endMinute: 60 },
      ],
    });
  });

  it('treats an end of 00:00 as midnight, without an empty second rule', () => {
    expect(
      windowsToRules([{ dayOfWeek: 'monday', start: '20:00', end: '00:00' }]),
    ).toEqual({
      rules: [{ dayOfWeek: 'monday', startMinute: 1200, endMinute: 1440 }],
    });
  });

  it('keeps several windows, including two on the same day', () => {
    const result = windowsToRules([
      { dayOfWeek: 'monday', start: '08:00', end: '12:00' },
      { dayOfWeek: 'monday', start: '14:00', end: '18:00' },
    ]);

    expect('rules' in result && result.rules).toHaveLength(2);
  });

  it.each([
    [{ dayOfWeek: 'lunes', start: '08:00', end: '17:00' }, /unknown day/],
    [{ dayOfWeek: 'monday', start: '8:00', end: '17:00' }, /start/],
    [{ dayOfWeek: 'monday', start: '24:00', end: '17:00' }, /start/],
    [{ dayOfWeek: 'monday', start: '08:00', end: '25:00' }, /end/],
    [{ dayOfWeek: 'monday', start: '08:00', end: '08:00' }, /same time/],
  ])('rejects %o', (window, message) => {
    const result = windowsToRules([window as never]);

    expect('error' in result && result.error).toMatch(message);
  });

  it('reports which window is invalid', () => {
    const result = windowsToRules([
      { dayOfWeek: 'monday', start: '08:00', end: '17:00' },
      { dayOfWeek: 'tuesday', start: '08:00', end: '08:00' },
    ]);

    expect('error' in result && result.error).toMatch(/schedule\[1\]/);
  });
});

describe('rulesToWindows', () => {
  it('formats rules as HH:mm, sorted by day and start time', () => {
    expect(
      rulesToWindows([
        { dayOfWeek: 'tuesday', startMinute: 480, endMinute: 1020 },
        { dayOfWeek: 'monday', startMinute: 840, endMinute: 1080 },
        { dayOfWeek: 'monday', startMinute: 480, endMinute: 720 },
      ]),
    ).toEqual([
      { dayOfWeek: 'monday', start: '08:00', end: '12:00' },
      { dayOfWeek: 'monday', start: '14:00', end: '18:00' },
      { dayOfWeek: 'tuesday', start: '08:00', end: '17:00' },
    ]);
  });
});
