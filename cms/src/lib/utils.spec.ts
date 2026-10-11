import { describe, expect, it } from 'vitest';
import { normalize } from './utils';

describe('normalize', () => {
  it('ignores accents and case, so searches match how people type', () => {
    expect(normalize('Torres del PÁRQUE')).toBe('torres del parque');
    expect(normalize('Peña Ñandú')).toBe('pena nandu');
  });

  it('leaves everything else alone', () => {
    expect(normalize('Apt 4-B / UTC-04:00')).toBe('apt 4-b / utc-04:00');
  });
});
