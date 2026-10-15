import { describe, expect, it } from 'vitest';
import { hasFilters, PAGE_SIZE, parseFilters, toApiQuery } from './filters';

const gate = '5e7a9c1d-3f2b-4a6c-8d0e-2f4a6c8e0b1d';

describe('parseFilters', () => {
  it('reads the filters from the URL', () => {
    expect(
      parseFilters({
        contract: 'ignored here',
        result: 'denied',
        direction: 'exit',
        gate,
        from: '2026-10-01',
        to: '2026-10-31',
      }),
    ).toEqual({
      result: 'denied',
      direction: 'exit',
      gateId: gate,
      unitId: undefined,
      fromDay: '2026-10-01',
      toDay: '2026-10-31',
    });
  });

  it('takes a search of 2 to 60 characters, trimmed', () => {
    expect(parseFilters({ q: '  0412-123 ' }).search).toBe('0412-123');
    expect(parseFilters({ q: 'm' }).search).toBeUndefined();
    expect(parseFilters({ q: 'x'.repeat(61) }).search).toBeUndefined();
  });

  it('drops malformed values instead of failing', () => {
    const filters = parseFilters({
      result: 'maybe',
      direction: 'sideways',
      gate: 'not-a-uuid',
      unit: ['two', 'values'],
      from: '2026-02-30',
    });

    expect(hasFilters(filters)).toBe(false);
  });
});

describe('toApiQuery', () => {
  it("turns whole days in the building's zone into the API's [from, to)", () => {
    expect(
      toApiQuery(
        {
          result: 'granted',
          direction: 'entry',
          fromDay: '2026-10-11',
          toDay: '2026-10-11',
          search: 'maría',
        },
        'America/Caracas',
        'cursor-1',
      ),
    ).toEqual({
      result: 'granted',
      direction: 'entry',
      gateId: undefined,
      unitId: undefined,
      from: '2026-10-11T04:00:00.000Z',
      to: '2026-10-12T04:00:00.000Z',
      search: 'maría',
      cursor: 'cursor-1',
      limit: PAGE_SIZE,
    });
  });
});
