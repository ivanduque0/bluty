import { DeviceMismatchError } from '../../../app-auth/domain/app-auth-errors.js';
import type { AppPrincipal } from '../../../app-auth/application/ports/app-access-token-issuer.js';
import { GateNotFoundError } from '../../../gates/domain/gate-errors.js';
import { MembershipNotFoundError } from '../../../memberships/domain/membership-errors.js';
import { EventIdTakenError } from '../../domain/remote-opening-errors.js';
import { createRemoteOpeningTestKit } from '../testing/in-memory-remote-opening.js';

const EVENT = '6f1d2c3b-4a5e-4f60-8172-9a0b1c2d3e4f';
const GATE = '9a000000-0000-4000-8000-000000000001';
const OTHER_GATE = '9a000000-0000-4000-8000-000000000002';
const FOREIGN_GATE = '9a000000-0000-4000-8000-000000000003';
const MEMBERSHIP = '3b000000-0000-4000-8000-000000000001';
const OTHER_MEMBERSHIP = '3b000000-0000-4000-8000-000000000002';
const CONTROLLER = '0c000000-0000-4000-8000-000000000001';
const OTHER_CONTROLLER = '0c000000-0000-4000-8000-000000000002';

describe('OpenGateUseCase', () => {
  let kit: ReturnType<typeof createRemoteOpeningTestKit>;
  let principal: AppPrincipal;

  const request = (overrides: object = {}) => ({
    eventId: EVENT,
    gateId: GATE,
    membershipId: MEMBERSHIP,
    direction: 'entry' as const,
    ...overrides,
  });
  const open = (overrides: object = {}, deviceIdentifier = 'maria-android') =>
    kit.open.execute(principal, deviceIdentifier, request(overrides));
  /** Lets a request in flight reach its wait (the in-memory adapters answer at once). */
  const settled = () => new Promise((resolve) => setTimeout(resolve, 10));
  /** The controller's report of the opening, as it reaches the API over MQTT. */
  const report = (overrides: object = {}) =>
    kit.applyReport.execute(CONTROLLER, {
      eventId: EVENT,
      channel: 'remote',
      gateId: GATE,
      result: 'granted',
      reason: null,
      ...overrides,
    });

  beforeEach(() => setUp());

  /** A short wait by default; the tests that race a retry against it need a longer one. */
  async function setUp(timeoutMs?: number) {
    kit = createRemoteOpeningTestKit({ timeoutMs });
    const device = await kit.devices.bind({
      userId: 'user-1',
      deviceIdentifier: 'maria-android',
      deviceName: null,
      platform: 'android',
    });
    principal = { userId: 'user-1', deviceId: device.id };
    kit.readModel.addMembership(MEMBERSHIP, 'user-1');
    kit.readModel.addMembership(OTHER_MEMBERSHIP, 'user-2');
    kit.readModel.gates.set(GATE, {
      id: GATE,
      contractId: 'torres',
      name: 'Main gate',
    });
    kit.readModel.gates.set(OTHER_GATE, {
      id: OTHER_GATE,
      contractId: 'torres',
      name: 'Side door',
    });
    kit.readModel.gates.set(FOREIGN_GATE, {
      id: FOREIGN_GATE,
      contractId: 'quinta',
      name: 'Garage',
    });
    kit.readModel.controllers.push({
      id: CONTROLLER,
      gateIds: [GATE, OTHER_GATE],
      lastSeenAt: new Date('2026-11-02T14:59:00Z'),
    });
    kit.events.controllerGates.set(CONTROLLER, new Set([GATE, OTHER_GATE]));
  }

  it('opens the gate when the controller reports it opened', async () => {
    kit.commands.onSend = () => void report();

    await expect(open()).resolves.toEqual({
      eventId: EVENT,
      result: 'granted',
      reason: null,
    });

    expect(kit.commands.sent).toEqual([
      {
        controllerId: CONTROLLER,
        command: {
          eventId: EVENT,
          gateId: GATE,
          direction: 'entry',
          expiresAt: kit.clock.now().getTime() + kit.timeoutMs,
        },
      },
    ]);
    expect(kit.events.rows.get(EVENT)).toMatchObject({
      channel: 'remote',
      gateId: GATE,
      membershipId: MEMBERSHIP,
      direction: 'entry',
      result: 'granted',
      reason: null,
      occurredAt: kit.clock.now(),
      reportedByApp: true,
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
    expect(kit.events.deviceIdentifiers.get(EVENT)).toBe('maria-android');
  });

  it('counts a reply that arrives before the command is even acknowledged', async () => {
    // The wait must be registered before publishing, or this reply would find nobody.
    kit.commands.onSend = () =>
      void kit.pending.resolve(EVENT, { result: 'granted' });

    await expect(open()).resolves.toMatchObject({ result: 'granted' });
  });

  it('records the failure the controller reports, with its reason', async () => {
    kit.commands.onSend = () =>
      void report({ result: 'failed', reason: 'actuator_unreachable' });

    await expect(open()).resolves.toEqual({
      eventId: EVENT,
      result: 'failed',
      reason: 'actuator_unreachable',
    });
    expect(kit.events.rows.get(EVENT)).toMatchObject({
      result: 'failed',
      reason: 'actuator_unreachable',
      reportedByDevice: true,
    });
  });

  it('gives up after the timeout when the controller never answers', async () => {
    const started = Date.now();

    await expect(open()).resolves.toEqual({
      eventId: EVENT,
      result: 'failed',
      reason: 'controller_timeout',
    });

    expect(Date.now() - started).toBeGreaterThanOrEqual(kit.timeoutMs - 5);
    expect(kit.commands.sent).toHaveLength(1);
    expect(kit.events.rows.get(EVENT)).toMatchObject({
      result: 'failed',
      reason: 'controller_timeout',
      reportedByDevice: false,
    });
  });

  it('stops waiting at the timeout even when publishing never finishes', async () => {
    kit.commands.hang = true;

    await expect(open()).resolves.toMatchObject({
      reason: 'controller_timeout',
    });
  });

  it('records the attempt before sending, so a crash halfway leaves it in the log', async () => {
    kit.commands.onSend = () => {
      expect(kit.events.rows.get(EVENT)).toMatchObject({
        result: 'failed',
        reason: 'controller_timeout',
      });
      void report();
    };

    await open();
    expect.assertions(1);
  });

  it('sends the command to the online controller heard from last', async () => {
    kit.readModel.controllers.push({
      id: OTHER_CONTROLLER,
      gateIds: [GATE],
      lastSeenAt: new Date('2026-11-02T14:59:30Z'),
    });
    kit.readModel.controllers.push({
      id: '0c000000-0000-4000-8000-000000000003',
      gateIds: [GATE],
      lastSeenAt: new Date('2026-11-02T14:59:50Z'),
      status: 'offline',
    });
    kit.readModel.controllers.push({
      id: '0c000000-0000-4000-8000-000000000004',
      gateIds: [GATE],
      lastSeenAt: new Date('2026-11-02T14:59:55Z'),
      connectivity: 'ble_only',
    });

    await open();

    expect(kit.commands.sent.map((s) => s.controllerId)).toEqual([
      OTHER_CONTROLLER,
    ]);
  });

  it('fails at once with controller_offline when no controller of the gate is online', async () => {
    kit.readModel.controllers[0]!.status = 'offline';

    await expect(open()).resolves.toEqual({
      eventId: EVENT,
      result: 'failed',
      reason: 'controller_offline',
    });

    expect(kit.commands.sent).toEqual([]);
    expect(kit.events.rows.get(EVENT)).toMatchObject({
      channel: 'remote',
      result: 'failed',
      reason: 'controller_offline',
    });
  });

  it('fails with controller_offline when the API runs without the device link', async () => {
    kit.commands.available = false;

    await expect(open()).resolves.toMatchObject({
      result: 'failed',
      reason: 'controller_offline',
    });
    expect(kit.commands.sent).toEqual([]);
    expect(kit.events.rows.get(EVENT)?.reason).toBe('controller_offline');
  });

  it('fails with controller_offline when the link goes away while sending', async () => {
    kit.commands.failWithUnavailable = true;

    await expect(open()).resolves.toMatchObject({
      result: 'failed',
      reason: 'controller_offline',
    });
    expect(kit.events.rows.get(EVENT)?.reason).toBe('controller_offline');
  });

  it('denies and records it when the schedule does not allow it now', async () => {
    kit.readModel.addMembership(MEMBERSHIP, 'user-1', {
      role: 'employee',
      scheduleMode: 'scheduled',
      scheduleRules: [],
    });

    await expect(open()).resolves.toEqual({
      eventId: EVENT,
      result: 'denied',
      reason: 'outside_schedule',
    });

    expect(kit.commands.sent).toEqual([]);
    expect(kit.events.rows.get(EVENT)).toMatchObject({
      channel: 'remote',
      result: 'denied',
      reason: 'outside_schedule',
      reportedByApp: true,
      reportedByDevice: false,
    });
  });

  it('denies a member whose remote opening is restricted', async () => {
    kit.restrictions.byMembership.set(MEMBERSHIP, {
      gateIds: { contract: new Set(), unit: new Set(), membership: new Set() },
      services: {
        contract: new Set(),
        unit: new Set(['remote_open']),
        membership: new Set(),
      },
    });

    await expect(open()).resolves.toMatchObject({
      result: 'denied',
      reason: 'service_restricted',
    });
    expect(kit.commands.sent).toEqual([]);
    expect(kit.events.rows.get(EVENT)?.result).toBe('denied');
  });

  it('refuses a device that is not the session one', async () => {
    await expect(open({}, 'another-phone')).rejects.toThrow(
      DeviceMismatchError,
    );
    expect(kit.events.rows.size).toBe(0);
  });

  it.each([
    ['of another user', OTHER_MEMBERSHIP],
    ['that does not exist', '3b000000-0000-4000-8000-000000000009'],
  ])('refuses a membership %s', async (_case, membershipId) => {
    await expect(open({ membershipId })).rejects.toThrow(
      MembershipNotFoundError,
    );
    expect(kit.events.rows.size).toBe(0);
  });

  it.each([
    ['that does not exist', '9a000000-0000-4000-8000-000000000009'],
    ['of another contract', FOREIGN_GATE],
  ])('refuses a gate %s, recording nothing', async (_case, gateId) => {
    await expect(open({ gateId })).rejects.toThrow(GateNotFoundError);
    expect(kit.events.rows.size).toBe(0);
    expect(kit.commands.sent).toEqual([]);
  });

  it('answers a retried request with the stored outcome, without a second command', async () => {
    kit.commands.onSend = () => void report();
    await open();

    await expect(open()).resolves.toEqual({
      eventId: EVENT,
      result: 'granted',
      reason: null,
    });
    expect(kit.commands.sent).toHaveLength(1);
  });

  it('a retry while the first request still waits joins its wait, sending no second command', async () => {
    await setUp(1_000);
    const first = open();
    await vi.waitFor(() => expect(kit.commands.sent).toHaveLength(1));

    const retry = open();
    await settled();
    await report();

    await expect(retry).resolves.toEqual({
      eventId: EVENT,
      result: 'granted',
      reason: null,
    });
    await expect(first).resolves.toMatchObject({ result: 'granted' });
    expect(kit.commands.sent).toHaveLength(1);
    expect(kit.events.rows.get(EVENT)?.result).toBe('granted');
  });

  it('a retry that joined the wait completes the attempt with the reply', async () => {
    await setUp(1_000);
    // The reply reaches the retry's waiter only, e.g. the first instance went down.
    const first = open();
    await vi.waitFor(() => expect(kit.commands.sent).toHaveLength(1));
    const retry = open();
    await settled();
    await kit.pending.resolve(EVENT, {
      result: 'failed',
      reason: 'actuator_rejected',
    });

    await expect(retry).resolves.toMatchObject({
      result: 'failed',
      reason: 'actuator_rejected',
    });
    await first;
    expect(kit.events.rows.get(EVENT)).toMatchObject({
      result: 'failed',
      reason: 'actuator_rejected',
    });
  });

  it('a retry that joined just after the reply came returns what the first request stored', async () => {
    await setUp(300);
    const first = open();
    await vi.waitFor(() => expect(kit.commands.sent).toHaveLength(1));
    // The reply reaches the first request between the retry reading the provisional row
    // and registering its own wait: the retry's wait never hears it.
    const findEvent = kit.events.findEvent.bind(kit.events);
    kit.events.findEvent = async (eventId) => {
      kit.events.findEvent = findEvent;
      const stored = await findEvent(eventId);
      await report({ result: 'failed', reason: 'actuator_unreachable' });
      await first;
      return stored;
    };

    await expect(open()).resolves.toEqual({
      eventId: EVENT,
      result: 'failed',
      reason: 'actuator_unreachable',
    });
    await expect(first).resolves.toMatchObject({
      reason: 'actuator_unreachable',
    });
    expect(kit.commands.sent).toHaveLength(1);
  });

  it('a retry that joined the wait answers controller_timeout when nobody replied', async () => {
    await setUp(200);
    const first = open();
    await vi.waitFor(() => expect(kit.commands.sent).toHaveLength(1));

    await expect(open()).resolves.toEqual({
      eventId: EVENT,
      result: 'failed',
      reason: 'controller_timeout',
    });
    await expect(first).resolves.toMatchObject({
      reason: 'controller_timeout',
    });
    expect(kit.events.rows.get(EVENT)?.reason).toBe('controller_timeout');
  });

  it('a retry after the wait ended returns the stored timeout at once', async () => {
    await open();
    kit.clock.advanceBy(kit.timeoutMs);
    const started = Date.now();

    await expect(open()).resolves.toEqual({
      eventId: EVENT,
      result: 'failed',
      reason: 'controller_timeout',
    });
    expect(Date.now() - started).toBeLessThan(kit.timeoutMs / 2);
    expect(kit.commands.sent).toHaveLength(1);
  });

  it('answers a retried denied request with its reason', async () => {
    kit.readModel.addMembership(MEMBERSHIP, 'user-1', { suspended: true });
    await open();
    kit.readModel.addMembership(MEMBERSHIP, 'user-1');

    await expect(open()).resolves.toEqual({
      eventId: EVENT,
      result: 'denied',
      reason: 'membership_suspended',
    });
    expect(kit.commands.sent).toEqual([]);
  });

  it.each([
    ['another gate', { gateId: OTHER_GATE }],
    [
      'another membership',
      { membershipId: '3b000000-0000-4000-8000-00000000000a' },
    ],
  ])('refuses an eventId already used for %s', async (_case, overrides) => {
    kit.readModel.addMembership(
      '3b000000-0000-4000-8000-00000000000a',
      'user-1',
    );
    kit.commands.onSend = () => void report();
    await open();
    const before = kit.events.rows.get(EVENT);

    await expect(open(overrides)).rejects.toThrow(EventIdTakenError);
    expect(kit.events.rows.get(EVENT)).toEqual(before);
    expect(kit.commands.sent).toHaveLength(1);
  });

  it('refuses an eventId of a BLE event, even of the same member and gate', async () => {
    kit.events.rows.set(EVENT, {
      id: EVENT,
      gateId: GATE,
      membershipId: MEMBERSHIP,
      channel: 'ble',
      direction: 'entry',
      result: 'granted',
      reason: null,
      occurredAt: kit.clock.now(),
      receivedAt: kit.clock.now(),
      reportedByApp: true,
      reportedByDevice: false,
      snapshotFromApp: true,
      snapshot: {
        userFullName: 'María Gómez',
        userPhone: '+584121234567',
        unitLabel: 'Apt 4B',
        contractName: 'Torres del Parque',
        gateName: 'Main gate',
      },
      userId: 'user-1',
    });

    await expect(open()).rejects.toThrow(EventIdTakenError);
    expect(kit.commands.sent).toEqual([]);
  });
});
