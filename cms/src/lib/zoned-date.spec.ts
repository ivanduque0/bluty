import { describe, expect, it } from 'vitest';
import { dayRange, isDay, nextDay, startOfDay, today } from './zoned-date';

describe('startOfDay', () => {
  it('finds midnight in the building, not in UTC', () => {
    // Caracas is UTC−4 all year.
    expect(startOfDay('2026-10-11', 'America/Caracas').toISOString()).toBe(
      '2026-10-11T04:00:00.000Z',
    );
    expect(startOfDay('2026-10-11', 'Asia/Tokyo').toISOString()).toBe(
      '2026-10-10T15:00:00.000Z',
    );
  });

  it('follows daylight saving time', () => {
    // Dublin: UTC+1 in summer, UTC+0 in winter.
    expect(startOfDay('2026-07-01', 'Europe/Dublin').toISOString()).toBe(
      '2026-06-30T23:00:00.000Z',
    );
    expect(startOfDay('2026-12-01', 'Europe/Dublin').toISOString()).toBe(
      '2026-12-01T00:00:00.000Z',
    );
  });
});

describe('dayRange', () => {
  it('covers both days whole: from the first midnight to the one after the last day', () => {
    expect(dayRange('America/Caracas', '2026-10-01', '2026-10-31')).toEqual({
      from: '2026-10-01T04:00:00.000Z',
      to: '2026-11-01T04:00:00.000Z',
    });
  });

  it('leaves out a missing end', () => {
    expect(dayRange('America/Caracas', undefined, '2026-10-31')).toEqual({
      from: undefined,
      to: '2026-11-01T04:00:00.000Z',
    });
  });
});

describe('day helpers', () => {
  it('rolls over months and years', () => {
    expect(nextDay('2026-12-31')).toBe('2027-01-01');
    expect(nextDay('2028-02-28')).toBe('2028-02-29');
  });

  it("knows today in the building's zone", () => {
    // 02:00 UTC is still the previous evening in Caracas.
    expect(today('America/Caracas', new Date('2026-10-12T02:00:00Z'))).toBe(
      '2026-10-11',
    );
  });

  it('accepts only real days', () => {
    expect(isDay('2026-10-11')).toBe(true);
    expect(isDay('2026-02-30')).toBe(false);
    expect(isDay('11/10/2026')).toBe(false);
    expect(isDay(undefined)).toBe(false);
  });
});
