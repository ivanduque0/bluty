import { decodeAppUserCursor, encodeAppUserCursor } from './app-user-cursor.js';

describe('app user cursor', () => {
  it('round-trips, whatever the name contains', () => {
    const cursor = {
      name: 'maria | "gomez"',
      id: '1b2c3d4e-5f6a-4b7c-8d9e-0f1a2b3c4d5e',
    };

    expect(decodeAppUserCursor(encodeAppUserCursor(cursor))).toEqual(cursor);
  });

  it('rejects anything it did not produce', () => {
    for (const value of [
      'garbage',
      '',
      Buffer.from('[1,2]').toString('base64url'),
    ]) {
      expect(decodeAppUserCursor(value)).toBeNull();
    }
  });
});
