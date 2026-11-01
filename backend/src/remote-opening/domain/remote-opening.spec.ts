import {
  CONTROLLER_OFFLINE,
  CONTROLLER_TIMEOUT,
  openCommandFor,
  outcomeOf,
  parseRemoteReport,
} from './remote-opening.js';

const EVENT = '6f1d2c3b-4a5e-4f60-8172-9a0b1c2d3e4f';
const GATE = '9a000000-0000-4000-8000-000000000001';

describe('parseRemoteReport', () => {
  // As the controller publishes it on events/access after a cmd/open.
  const report = (overrides: object = {}) => ({
    eventId: EVENT,
    channel: 'remote',
    gateId: GATE,
    result: 'granted',
    reason: null,
    ...overrides,
  });

  it('reads an opening the controller made', () => {
    expect(parseRemoteReport(report())).toEqual({
      eventId: EVENT,
      gateId: GATE,
      reply: { result: 'granted' },
    });
  });

  it('accepts a granted report without a reason field', () => {
    const { reason: _reason, ...withoutReason } = report();
    expect(parseRemoteReport(withoutReason)?.reply).toEqual({
      result: 'granted',
    });
  });

  it('reads a failure with the controller reason', () => {
    expect(
      parseRemoteReport(
        report({ result: 'failed', reason: 'actuator_unreachable' }),
      )?.reply,
    ).toEqual({ result: 'failed', reason: 'actuator_unreachable' });
  });

  it.each([
    ['not an object', 'granted'],
    ['null', null],
    ['an array', []],
    ['another channel', report({ channel: 'ble' })],
    ['no channel', report({ channel: undefined })],
    ['an eventId that is not a UUID', report({ eventId: 'abc' })],
    ['a numeric eventId', report({ eventId: 42 })],
    ['a gateId that is not a UUID', report({ gateId: 'main-gate' })],
    [
      'a denied result (denials are the backend’s)',
      report({ result: 'denied' }),
    ],
    ['an unknown result', report({ result: 'opened' })],
    ['a granted result with a reason', report({ reason: 'actuator_rejected' })],
    ['a failure without a reason', report({ result: 'failed', reason: null })],
    [
      'a failure with an unknown reason',
      report({ result: 'failed', reason: 'controller_timeout' }),
    ],
  ])('refuses %s', (_case, payload) => {
    expect(parseRemoteReport(payload)).toBeNull();
  });
});

describe('outcomeOf', () => {
  it('maps the controller reply, or its absence, to the stored result', () => {
    expect(outcomeOf({ result: 'granted' })).toEqual({
      result: 'granted',
      reason: null,
    });
    expect(
      outcomeOf({ result: 'failed', reason: 'actuator_rejected' }),
    ).toEqual({ result: 'failed', reason: 'actuator_rejected' });
    expect(outcomeOf('timeout')).toEqual({
      result: 'failed',
      reason: CONTROLLER_TIMEOUT,
    });
  });

  it('names the failures only the backend can see', () => {
    expect([CONTROLLER_OFFLINE, CONTROLLER_TIMEOUT]).toEqual([
      'controller_offline',
      'controller_timeout',
    ]);
  });
});

describe('openCommandFor', () => {
  it('expires when the request stops waiting, in epoch milliseconds', () => {
    expect(
      openCommandFor(
        { eventId: EVENT, gateId: GATE, direction: 'exit' },
        new Date('2026-11-01T12:00:00.000Z'),
        15_000,
      ),
    ).toEqual({
      eventId: EVENT,
      gateId: GATE,
      direction: 'exit',
      expiresAt: new Date('2026-11-01T12:00:15.000Z').getTime(),
    });
  });
});
