import { describe, expect, it } from 'vitest';
import { parseOpeningReply } from './opening-reply.js';

describe('parseOpeningReply', () => {
  it('accepts a granted reply, dropping any reason', () => {
    expect(parseOpeningReply({ result: 'granted', reason: 'x' })).toEqual({
      result: 'granted',
    });
  });

  it('accepts a failed reply with its reason', () => {
    expect(
      parseOpeningReply({ result: 'failed', reason: 'actuator_rejected' }),
    ).toEqual({ result: 'failed', reason: 'actuator_rejected' });
  });

  it.each([
    null,
    'granted',
    {},
    { result: 'denied' },
    { result: 'failed' },
    { result: 'failed', reason: '' },
    { result: 'failed', reason: 3 },
  ])('rejects %j', (value) => {
    expect(parseOpeningReply(value)).toBeNull();
  });
});
