import type { ReportedEvent } from '../../domain/access-event.js';
import { createAccessEventsTestKit } from '../testing/in-memory-access-events.js';

const EVENT = '6f1d2c3b-4a5e-4f60-8172-9a0b1c2d3e4f';
const CONTROLLER = '0c000000-0000-4000-8000-000000000001';
const GATE = '9a000000-0000-4000-8000-000000000001';
const OTHER_GATE = '9a000000-0000-4000-8000-000000000002';
const MEMBERSHIP = '3b000000-0000-4000-8000-000000000001';
const FOREIGN_MEMBERSHIP = '3b000000-0000-4000-8000-000000000002';

describe('ReportControllerEventUseCase', () => {
  let kit: ReturnType<typeof createAccessEventsTestKit>;

  // As the controller publishes it: the fields of the app's signed BLE command (ADR-0011).
  const payload = (overrides: object = {}) => ({
    eventId: EVENT,
    gateId: GATE,
    membershipId: MEMBERSHIP,
    deviceIdentifier: 'android-id',
    direction: 'entry',
    occurredAt: new Date('2026-10-10T08:00:00Z').getTime(),
    result: 'granted',
    ...overrides,
  });
  const fromController = (overrides: object = {}) =>
    kit.reportFromController.execute(CONTROLLER, payload(overrides));

  const appEvent = (overrides: Partial<ReportedEvent> = {}): ReportedEvent => ({
    id: EVENT,
    gateId: GATE,
    membershipId: MEMBERSHIP,
    direction: 'entry',
    result: 'failed',
    reason: 'timeout',
    occurredAt: new Date('2026-10-10T08:00:00Z'),
    snapshot: {
      userFullName: 'María G.',
      userPhone: '+584121234567',
      unitLabel: '4B',
      contractName: 'Torres',
      gateName: 'Main',
    },
    ...overrides,
  });
  let deviceId: string;
  const fromApp = (event: ReportedEvent) =>
    kit.report.execute({ userId: 'user-1', deviceId }, 'android-id', [event]);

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
    kit.events.gates.set(GATE, 'torres');
    kit.events.gates.set(OTHER_GATE, 'torres');
    kit.events.gateNames.set(GATE, 'Main gate');
    kit.events.controllerGates.set(CONTROLLER, new Set([GATE]));
    kit.events.memberships.set(MEMBERSHIP, {
      userId: 'user-1',
      contractId: 'torres',
    });
    kit.events.memberships.set(FOREIGN_MEMBERSHIP, {
      userId: 'user-2',
      contractId: 'quinta',
    });
    for (const id of [MEMBERSHIP, FOREIGN_MEMBERSHIP]) {
      kit.events.membershipNames.set(id, {
        userFullName: 'María Gómez',
        userPhone: '+584121234567',
        unitLabel: 'Apt 4B',
        contractName: 'Torres del Parque',
      });
    }
  });

  it('stores an opening only the controller reported, named from the backend data', async () => {
    await expect(fromController()).resolves.toEqual({ status: 'stored' });

    expect(kit.events.rows.get(EVENT)).toMatchObject({
      channel: 'ble',
      gateId: GATE,
      membershipId: MEMBERSHIP,
      direction: 'entry',
      result: 'granted',
      reason: null,
      occurredAt: new Date('2026-10-10T08:00:00Z'),
      reportedByApp: false,
      reportedByDevice: true,
      snapshotFromApp: false,
      snapshot: {
        userFullName: 'María Gómez',
        userPhone: '+584121234567',
        unitLabel: 'Apt 4B',
        contractName: 'Torres del Parque',
        gateName: 'Main gate',
      },
    });
  });

  it('stores a failure with the reason the controller gave', async () => {
    await fromController({ result: 'failed', reason: 'actuator_unreachable' });

    expect(kit.events.rows.get(EVENT)).toMatchObject({
      result: 'failed',
      reason: 'actuator_unreachable',
    });
  });

  it('when the app reports the same event later, the app wins: result, reason and names', async () => {
    await fromController();

    await fromApp(appEvent());

    expect(kit.events.rows.get(EVENT)).toMatchObject({
      result: 'failed',
      reason: 'timeout',
      reportedByApp: true,
      reportedByDevice: true,
      snapshotFromApp: true,
      snapshot: { userFullName: 'María G.', gateName: 'Main' },
    });
  });

  it('when the app reported first, the controller only marks that it reported too', async () => {
    await fromApp(appEvent());

    await expect(
      fromController({ result: 'failed', reason: 'actuator_rejected' }),
    ).resolves.toEqual({ status: 'duplicate' });

    expect(kit.events.rows.get(EVENT)).toMatchObject({
      result: 'failed',
      reason: 'timeout',
      reportedByApp: true,
      reportedByDevice: true,
      snapshot: { userFullName: 'María G.' },
    });
  });

  it('a repeated controller report (QoS 1 redelivery) changes nothing', async () => {
    await fromController();

    await expect(fromController()).resolves.toEqual({ status: 'duplicate' });
    expect(kit.events.rows.size).toBe(1);
  });

  it.each([
    ['a payload that is not an event', { result: 'denied' }, 'invalid_payload'],
    [
      'a gate this controller does not drive',
      { gateId: OTHER_GATE },
      'gate_not_driven',
    ],
    [
      'an unknown membership',
      { membershipId: '3b000000-0000-4000-8000-000000000009' },
      'membership_not_found',
    ],
    [
      'a membership of another contract',
      { membershipId: FOREIGN_MEMBERSHIP },
      'membership_not_in_contract',
    ],
    [
      'a time in the future',
      { occurredAt: new Date('2026-10-11T13:00:00Z').getTime() },
      'occurred_in_future',
    ],
    [
      'a time over 30 days old',
      { occurredAt: new Date('2026-08-01T00:00:00Z').getTime() },
      'too_old',
    ],
  ])('ignores %s', async (_case, overrides, reason) => {
    await expect(fromController(overrides)).resolves.toEqual({
      status: 'ignored',
      reason,
    });
    expect(kit.events.rows.size).toBe(0);
  });

  it('ignores a report from a topic id that is not a controller id', async () => {
    await expect(
      kit.reportFromController.execute('e2e-controller', payload()),
    ).resolves.toEqual({ status: 'ignored', reason: 'gate_not_driven' });
  });

  it('never overwrites an event of another member or gate', async () => {
    kit.events.controllerGates.set(CONTROLLER, new Set([GATE, OTHER_GATE]));
    kit.events.gateNames.set(OTHER_GATE, 'Side door');
    await fromController();

    await expect(fromController({ gateId: OTHER_GATE })).resolves.toEqual({
      status: 'ignored',
      reason: 'event_id_conflict',
    });
    expect(kit.events.rows.get(EVENT)?.gateId).toBe(GATE);
  });

  it('never touches a remote opening with the same id, even of the same member and gate', async () => {
    await kit.events.recordRemoteAttempt({
      id: EVENT,
      gateId: GATE,
      membershipId: MEMBERSHIP,
      direction: 'entry',
      occurredAt: new Date('2026-10-10T08:00:00Z'),
      deviceIdentifier: 'android-id',
      result: 'failed',
      reason: 'controller_timeout',
      snapshot: { ...appEvent().snapshot },
    });
    const before = kit.events.rows.get(EVENT);

    await expect(fromController()).resolves.toEqual({
      status: 'ignored',
      reason: 'event_id_conflict',
    });
    expect(kit.events.rows.get(EVENT)).toEqual(before);
  });
});
