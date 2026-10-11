import { describe, expect, it } from 'vitest';
import { generatePassword, newPasswordProblem } from './password';

describe('newPasswordProblem', () => {
  it('accepts 12 to 128 characters, typed the same twice', () => {
    expect(newPasswordProblem('twelve-chars')).toBeNull();
    expect(newPasswordProblem('twelve-chars', 'twelve-chars')).toBeNull();
  });

  it('reports a wrong length before a mismatch', () => {
    expect(newPasswordProblem('short', 'other')).toBe('length');
    expect(newPasswordProblem('x'.repeat(129))).toBe('length');
  });

  it('reports a confirmation that differs', () => {
    expect(newPasswordProblem('twelve-chars', 'twelve-charz')).toBe('mismatch');
  });
});

describe('generatePassword', () => {
  it('makes 16 unambiguous characters, different every time', () => {
    const passwords = new Set(
      Array.from({ length: 50 }, () => generatePassword()),
    );

    expect(passwords.size).toBe(50);
    for (const password of passwords) {
      expect(password).toMatch(/^[a-km-np-zA-HJ-NP-Z2-9]{16}$/);
      expect(newPasswordProblem(password)).toBeNull();
    }
  });
});
