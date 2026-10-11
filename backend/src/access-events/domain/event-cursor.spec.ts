import { decodeCursor, encodeCursor } from './event-cursor.js';

describe('event cursors', () => {
  it('round-trips', () => {
    const cursor = {
      occurredAt: new Date('2026-10-11T12:00:00.123Z'),
      id: '3f1c2a9e-8b7d-4c6a-9e1f-2b3c4d5e6f70',
    };

    expect(decodeCursor(encodeCursor(cursor))).toEqual(cursor);
  });

  it.each(['', 'garbage', Buffer.from('not-a-date|x').toString('base64url')])(
    'rejects %o',
    (value) => {
      expect(decodeCursor(value)).toBeNull();
    },
  );
});
