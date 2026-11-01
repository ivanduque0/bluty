import { DeviceMismatchError } from '../../../app-auth/domain/app-auth-errors.js';
import type { ReportedEvent } from '../../domain/access-event.js';
import { createAccessEventsTestKit } from '../testing/in-memory-access-events.js';

const EVENT = '6f1d2c3b-4a5e-4f60-8172-9a0b1c2d3e4f';

describe('ReportAppEventsUseCase', () => {
  let kit: ReturnType<typeof createAccessEventsTestKit>;
  let deviceId: string;

  const event = (overrides: Partial<ReportedEvent> = {}): ReportedEvent => ({
    id: EVENT,
    gateId: 'main',
    membershipId: 'm1',
    direction: 'entry',
    result: 'granted',
    reason: null,
    occurredAt: new Date('2026-10-10T08:00:00Z'),
    snapshot: {
      userFullName: 'María Gómez',
      userPhone: '+584121234567',
      unitLabel: 'Apt 4B',
      contractName: 'Torres del Parque',
      gateName: 'Main gate',
    },
    ...overrides,
  });
  const report = (events: ReportedEvent[], identifier = 'android-id') =>
    kit.report.execute({ userId: 'user-1', deviceId }, identifier, events);

  beforeEach(async () => {
    kit = createAccessEventsTestKit();
    deviceId = (
      await kit.devices.bind({
        userId: 'user-1',
        deviceIdentifier: 'android-id',
        deviceName: null,
        platform: 'android',
      })
    ).id;
    kit.events.memberships.set('m1', {
      userId: 'user-1',
      contractId: 'torres',
    });
    kit.events.memberships.set('other', {
      userId: 'user-2',
      contractId: 'torres',
    });
    kit.events.gates.set('main', 'torres');
    kit.events.gates.set('elsewhere', 'quinta');
  });

  it('stores an event once, with the device identifier from the server', async () => {
    const first = await report([event(), event()]);

    expect(first).toEqual([
      { eventId: EVENT, status: 'stored' },
      { eventId: EVENT, status: 'duplicate' },
    ]);
    expect(kit.events.rows.size).toBe(1);
    expect(kit.events.rows.get(EVENT)).toMatchObject({
      channel: 'ble',
      reportedByApp: true,
    });
  });

  it('stores whether the person was entering or leaving, as chosen in the app', async () => {
    const exit = '00000000-0000-4000-8000-000000000009';

    await report([event(), event({ id: exit, direction: 'exit' })]);

    expect(kit.events.rows.get(EVENT)?.direction).toBe('entry');
    expect(kit.events.rows.get(exit)?.direction).toBe('exit');
  });

  it('keeps valid events when others in the batch are rejected', async () => {
    const ids = [1, 2, 3, 4, 5, 6].map(
      (n) => `00000000-0000-4000-8000-00000000000${n}`,
    );

    const results = await report([
      event({ id: ids[0] }),
      event({ id: ids[1], membershipId: 'other' }),
      event({ id: ids[2], gateId: 'elsewhere' }),
      event({ id: ids[3], result: 'denied', reason: null }),
      event({ id: ids[4], occurredAt: new Date('2026-08-01T00:00:00Z') }),
      event({ id: ids[5], occurredAt: new Date('2026-10-11T13:00:00Z') }),
    ]);

    expect(results.map((r) => ('reason' in r ? r.reason : r.status))).toEqual([
      'stored',
      'membership_not_found',
      'gate_not_in_contract',
      'invalid_reason',
      'too_old',
      'occurred_in_future',
    ]);
    expect([...kit.events.rows.keys()]).toEqual([ids[0]]);
  });

  it('never overwrites an event of another member or gate', async () => {
    kit.events.memberships.set('m2', {
      userId: 'user-1',
      contractId: 'torres',
    });
    await report([event()]);

    const [result] = await report([event({ membershipId: 'm2' })]);

    expect(result).toEqual({
      eventId: EVENT,
      status: 'rejected',
      reason: 'event_id_conflict',
    });
    expect(kit.events.rows.get(EVENT)?.membershipId).toBe('m1');
  });

  it('never touches a remote opening with the same id, even of the same member and gate', async () => {
    await kit.events.recordRemoteAttempt({
      id: EVENT,
      gateId: 'main',
      membershipId: 'm1',
      direction: 'entry',
      occurredAt: new Date('2026-10-10T08:00:00Z'),
      deviceIdentifier: 'android-id',
      result: 'failed',
      reason: 'controller_timeout',
      snapshot: { ...event().snapshot, gateName: 'Main gate (backend)' },
    });
    const before = kit.events.rows.get(EVENT);

    const [result] = await report([event()]);

    expect(result).toEqual({
      eventId: EVENT,
      status: 'rejected',
      reason: 'event_id_conflict',
    });
    expect(kit.events.rows.get(EVENT)).toEqual(before);
  });

  it('still merges with a BLE event of the same member and gate the controller reported', async () => {
    kit.events.rows.set(EVENT, {
      ...event(),
      channel: 'ble',
      receivedAt: kit.clock.now(),
      reportedByApp: false,
      reportedByDevice: true,
      snapshotFromApp: false,
      userId: 'user-1',
    });

    const [result] = await report([
      event({ result: 'failed', reason: 'timeout' }),
    ]);

    expect(result).toEqual({ eventId: EVENT, status: 'duplicate' });
    expect(kit.events.rows.get(EVENT)).toMatchObject({
      result: 'failed',
      reason: 'timeout',
      reportedByApp: true,
      reportedByDevice: true,
    });
  });

  it('on a repeated report only refreshes the names, keeping result, direction and time', async () => {
    await report([event({ result: 'failed', reason: 'timeout' })]);

    await report([
      event({
        direction: 'exit',
        result: 'granted',
        reason: null,
        occurredAt: new Date('2026-10-10T09:00:00Z'),
        snapshot: { ...event().snapshot, gateName: 'Main gate (north)' },
      }),
    ]);

    expect(kit.events.rows.get(EVENT)).toMatchObject({
      result: 'failed',
      direction: 'entry',
      occurredAt: new Date('2026-10-10T08:00:00Z'),
      snapshot: { gateName: 'Main gate (north)' },
    });
  });

  it('rejects the whole batch from another phone', async () => {
    await expect(report([event()], 'another-phone')).rejects.toBeInstanceOf(
      DeviceMismatchError,
    );
    expect(kit.events.rows.size).toBe(0);
  });
});
