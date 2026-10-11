import { normalizePhone } from './phone.js';

describe('normalizePhone', () => {
  it.each([
    ['04121234567', '+584121234567'],
    ['0412-123-4567', '+584121234567'],
    ['0412 123 4567', '+584121234567'],
    ['4121234567', '+584121234567'],
    ['+58 412 1234567', '+584121234567'],
    ['0212 5551234', '+582125551234'],
  ])('reads %o as Venezuelan by default → %s', (input, expected) => {
    expect(normalizePhone(input)).toBe(expected);
  });

  it('keeps numbers from other countries when they include the country code', () => {
    expect(normalizePhone('+57 300 1234567')).toBe('+573001234567');
    expect(normalizePhone('+353 85 123 4567')).toBe('+353851234567');
  });

  it.each(['', '12345', 'not a phone', '+58 123'])('rejects %o', (input) => {
    expect(normalizePhone(input)).toBeNull();
  });
});
