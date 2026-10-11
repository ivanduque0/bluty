import { describe, expect, it } from 'vitest';
import { personSearch } from './person-search.js';

describe('personSearch', () => {
  it('searches names for text', () => {
    expect(personSearch('  María Gó ')).toEqual({
      name: 'María Gó',
      phoneDigits: null,
    });
  });

  it('matches a full number however it is written', () => {
    for (const written of ['0412-123-4567', '+58 412 1234567', '04121234567']) {
      expect(personSearch(written).phoneDigits).toBe('584121234567');
    }
  });

  it('matches part of a number by its digits, without the national 0', () => {
    expect(personSearch('0412-12').phoneDigits).toBe('41212');
    expect(personSearch('4567').phoneDigits).toBe('4567');
  });

  it('ignores too few digits to mean anything', () => {
    expect(personSearch('04').phoneDigits).toBeNull();
  });
});
