import { describe, expect, it } from 'vitest';
import { eventSearch } from './event-search.js';

describe('eventSearch', () => {
  it('searches names for text', () => {
    expect(eventSearch('  María Gó ')).toEqual({
      name: 'María Gó',
      phoneDigits: null,
    });
  });

  it('matches a full number however it is written', () => {
    for (const written of ['0412-123-4567', '+58 412 1234567', '04121234567']) {
      expect(eventSearch(written).phoneDigits).toBe('584121234567');
    }
  });

  it('matches part of a number by its digits, without the national 0', () => {
    expect(eventSearch('0412-12').phoneDigits).toBe('41212');
    expect(eventSearch('4567').phoneDigits).toBe('4567');
  });

  it('ignores too few digits to mean anything', () => {
    expect(eventSearch('04').phoneDigits).toBeNull();
  });
});
