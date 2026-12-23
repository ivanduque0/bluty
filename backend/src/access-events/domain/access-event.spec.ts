import { checkReportedEvent } from './access-event.js';

const now = new Date('2026-10-11T12:00:00Z');
const minutes = (n: number) => new Date(now.getTime() + n * 60_000);
const days = (n: number) => minutes(n * 24 * 60);

describe('checkReportedEvent', () => {
  it.each([
    ['granted', null],
    ['denied', 'outside_schedule'],
    ['denied', 'sync_expired'],
    ['failed', 'controller_rejected'],
    ['denied', 'invalid_role'],
    ['denied', 'invalid_schedule_mode'],
    ['denied', 'unknown_time_zone'],
    ['denied', 'not_in_synced_data'],
    ['failed', 'missing_key'],
    ['failed', 'invalid_key'],
    ['failed', 'actuator_unreachable'],
    ['failed', 'actuator_rejected'],
  ] as const)('accepts %s with reason %o', (result, reason) => {
    expect(checkReportedEvent({ result, reason, occurredAt: now }, now)).toBe(
      null,
    );
  });

  it.each([
    ['granted', 'outside_schedule'],
    ['denied', null],
    ['denied', 'timeout'],
    ['failed', 'gate_restricted'],
    ['denied', 'missing_key'],
    ['failed', 'not_in_synced_data'],
  ] as const)('rejects %s with reason %o', (result, reason) => {
    expect(checkReportedEvent({ result, reason, occurredAt: now }, now)).toBe(
      'invalid_reason',
    );
  });

  it('tolerates clocks up to 5 minutes fast and events up to 30 days old', () => {
    const at = (occurredAt: Date) =>
      checkReportedEvent({ result: 'granted', reason: null, occurredAt }, now);

    expect(at(minutes(5))).toBe(null);
    expect(at(minutes(6))).toBe('occurred_in_future');
    expect(at(days(-30))).toBe(null);
    expect(at(days(-31))).toBe('too_old');
  });
});
