import { describe, expect, it } from 'vitest';
import { normalizeText } from './normalize-text.js';

describe('normalizeText', () => {
  it('drops accents and case, so any spelling finds the name', () => {
    expect(normalizeText('María Gómez')).toBe('maria gomez');
    expect(normalizeText('PEÑA Ñandú')).toBe('pena nandu');
  });

  it('leaves everything else alone', () => {
    expect(normalizeText("O'Neill-Pérez 2")).toBe("o'neill-perez 2");
  });
});
