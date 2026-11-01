import type { AppPrincipal } from '../../../app-auth/application/ports/app-access-token-issuer.js';
import { createRemoteOpeningTestKit } from '../testing/in-memory-remote-opening.js';

const EVENT = '6f1d2c3b-4a5e-4f60-8172-9a0b1c2d3e4f';
const GATE = '9a000000-0000-4000-8000-000000000001';
const OTHER_GATE = '9a000000-0000-4000-8000-000000000002';
const MEMBERSHIP = '3b000000-0000-4000-8000-000000000001';
const CONTROLLER = '0c000000-0000-4000-8000-000000000001';
const STRANGER = '0c000000-0000-4000-8000-000000000009';

describe('ApplyRemoteReportUseCase', () => {
  let kit: ReturnType<typeof createRemoteOpeningTestKit>;
  let principal: AppPrincipal;

  const payload = (overrides: object = {}) => ({
    eventId: EVENT,
    channel: 'remote',
    gateId: GATE,
    result: 'granted',
    reason: null,
    ...overrides,
  });
  const report = (overrides: object = {}, controllerId = CONTROLLER) =>
    kit.applyReport.execute(controllerId, payload(overrides));
  /** A remote opening nobody answered: stored as failed · controller_timeout. */
  const timedOut = async () => {
    await expect(
      kit.open.execute(principal, 'maria-android', {
        eventId: EVENT,
        gateId: GATE,
        membershipId: MEMBERSHIP,
        direction: 'entry',
      }),
    ).resolves.toMatchObject({ reason: 'controller_timeout' });
  };

  beforeEach(async () => {
    kit = createRemoteOpeningTestKit();
    const device = await kit.devices.bind({
      userId: 'user-1',
      deviceIdentifier: 'maria-android',
      deviceName: null,
      platform: 'android',
    });
    principal = { userId: 'user-1', deviceId: device.id };
    kit.readModel.addMembership(MEMBERSHIP, 'user-1');
    kit.readModel.gates.set(GATE, {
      id: GATE,
      contractId: 'torres',
      name: 'Main gate',
    });
    kit.readModel.controllers.push({
      id: CONTROLLER,
      gateIds: [GATE, OTHER_GATE],
      lastSeenAt: new Date('2026-11-02T14:59:00Z'),
    });
    kit.events.controllerGates.set(CONTROLLER, new Set([GATE, OTHER_GATE]));
  });

  it('a late granted report turns a timed-out opening into granted', async () => {
    await timedOut();

    await expect(report()).resolves.toEqual({ status: 'applied' });

    expect(kit.events.rows.get(EVENT)).toMatchObject({
      result: 'granted',
      reason: null,
      reportedByDevice: true,
    });
  });

  it('a late failed report keeps controller_timeout, only marking the device report', async () => {
    await timedOut();

    await report({ result: 'failed', reason: 'actuator_rejected' });

    expect(kit.events.rows.get(EVENT)).toMatchObject({
      result: 'failed',
      reason: 'controller_timeout',
      reportedByDevice: true,
    });
  });

  it('never changes an outcome already settled by a reply', async () => {
    kit.commands.onSend = () =>
      void report({ result: 'failed', reason: 'actuator_unreachable' });
    await kit.open.execute(principal, 'maria-android', {
      eventId: EVENT,
      gateId: GATE,
      membershipId: MEMBERSHIP,
      direction: 'entry',
    });

    await report();

    expect(kit.events.rows.get(EVENT)).toMatchObject({
      result: 'failed',
      reason: 'actuator_unreachable',
    });
  });

  it('ignores a report for a gate the controller does not drive', async () => {
    await timedOut();

    await expect(report({}, STRANGER)).resolves.toEqual({
      status: 'ignored',
      reason: 'gate_not_driven',
    });
    expect(kit.events.rows.get(EVENT)).toMatchObject({
      result: 'failed',
      reason: 'controller_timeout',
      reportedByDevice: false,
    });
  });

  it('ignores a report naming another gate than the opening’s, and wakes no one', async () => {
    kit.commands.onSend = () => void report({ gateId: OTHER_GATE });

    await expect(
      kit.open.execute(principal, 'maria-android', {
        eventId: EVENT,
        gateId: GATE,
        membershipId: MEMBERSHIP,
        direction: 'entry',
      }),
    ).resolves.toMatchObject({ reason: 'controller_timeout' });
    await expect(report({ gateId: OTHER_GATE })).resolves.toEqual({
      status: 'ignored',
      reason: 'unknown_opening',
    });
    expect(kit.events.rows.get(EVENT)?.reportedByDevice).toBe(false);
  });

  it('ignores a report of a BLE event with the same id', async () => {
    kit.events.rows.set(EVENT, {
      id: EVENT,
      gateId: GATE,
      membershipId: MEMBERSHIP,
      channel: 'ble',
      direction: 'entry',
      result: 'failed',
      reason: 'timeout',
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

    await expect(report()).resolves.toEqual({
      status: 'ignored',
      reason: 'unknown_opening',
    });
    expect(kit.events.rows.get(EVENT)).toMatchObject({
      result: 'failed',
      reportedByDevice: false,
    });
  });

  it.each([
    ['an invalid payload', { result: 'denied' }, CONTROLLER],
    ['a topic id that is not a controller id', {}, 'e2e-controller'],
  ])('ignores %s', async (_case, overrides, controllerId) => {
    await expect(report(overrides, controllerId)).resolves.toMatchObject({
      status: 'ignored',
    });
  });
});
