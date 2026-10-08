import { isValidTimeZone } from './contract.js';

describe('isValidTimeZone', () => {
  it.each(['America/Bogota', 'Europe/Dublin', 'Asia/Tokyo', 'UTC'])(
    'accepts %s',
    (timeZone) => {
      expect(isValidTimeZone(timeZone)).toBe(true);
    },
  );

  it.each(['Mars/Olympus', 'Bogota', 'GMT+5', ''])('rejects %o', (timeZone) => {
    expect(isValidTimeZone(timeZone)).toBe(false);
  });
});
