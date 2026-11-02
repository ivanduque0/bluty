import { parseControllerEvent } from '../../access-events/domain/controller-event.js';
import { parseRemoteReport } from '../../remote-opening/domain/remote-opening.js';
import { parseStatusReport } from '../domain/controller-status.js';
import {
  bleReportFor,
  heartbeatFor,
  LAST_WILL,
  readOpenCommand,
  remoteReportFor,
} from './simulated-controller.js';

const EVENT_ID = '7f0e8a52-4c1b-4d6e-9a3f-2b5c8d1e0f47';
const GATE_ID = '1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d';
const MEMBERSHIP_ID = '9e8d7c6b-5a4f-4e3d-8c2b-1a0f9e8d7c6b';
const NOW = 1_800_000_000_000;

describe('simulated controller payloads', () => {
  it('a heartbeat the backend reads as online with its firmware and RSSI', () => {
    const payload = heartbeatFor({ firmware: '1.2.0', rssi: -61 });

    expect(payload).toEqual({ online: true, firmware: '1.2.0', rssi: -61 });
    expect(parseStatusReport(payload)).toEqual({
      online: true,
      firmwareVersion: '1.2.0',
      rssi: -61,
    });
  });

  it('a Last Will the backend reads as offline', () => {
    expect(JSON.parse(LAST_WILL)).toEqual({ online: false });
    expect(parseStatusReport(JSON.parse(LAST_WILL))).toEqual({
      online: false,
    });
  });

  it('a granted remote report for the command', () => {
    const payload = remoteReportFor(
      { eventId: EVENT_ID, gateId: GATE_ID, direction: 'entry', expiresAt: 0 },
      null,
    );

    expect(payload).toEqual({
      eventId: EVENT_ID,
      channel: 'remote',
      gateId: GATE_ID,
      result: 'granted',
      reason: null,
    });
    expect(parseRemoteReport(payload)).toEqual({
      eventId: EVENT_ID,
      gateId: GATE_ID,
      reply: { result: 'granted' },
    });
  });

  it('a failed remote report with the actuator reason', () => {
    const payload = remoteReportFor(
      { eventId: EVENT_ID, gateId: GATE_ID, direction: 'exit', expiresAt: 0 },
      'actuator_rejected',
    );

    expect(payload).toMatchObject({
      result: 'failed',
      reason: 'actuator_rejected',
    });
    expect(parseRemoteReport(payload)?.reply).toEqual({
      result: 'failed',
      reason: 'actuator_rejected',
    });
  });

  it('a BLE report the backend accepts, granted or failed', () => {
    const opening = {
      eventId: EVENT_ID,
      gateId: GATE_ID,
      membershipId: MEMBERSHIP_ID,
      deviceIdentifier: 'maria-android-id',
      direction: 'exit' as const,
      occurredAt: new Date(NOW),
    };

    const granted = bleReportFor(opening, null);
    const failed = bleReportFor(opening, 'actuator_unreachable');

    expect(granted).toEqual({
      eventId: EVENT_ID,
      gateId: GATE_ID,
      membershipId: MEMBERSHIP_ID,
      deviceIdentifier: 'maria-android-id',
      direction: 'exit',
      occurredAt: NOW,
      result: 'granted',
      reason: null,
    });
    expect(parseControllerEvent(granted)).toMatchObject({
      id: EVENT_ID,
      occurredAt: new Date(NOW),
      result: 'granted',
    });
    expect(parseControllerEvent(failed)).toMatchObject({
      result: 'failed',
      reason: 'actuator_unreachable',
    });
  });
});

describe('readOpenCommand', () => {
  const command = {
    eventId: EVENT_ID,
    gateId: GATE_ID,
    direction: 'entry',
    expiresAt: NOW + 15_000,
  };

  it('accepts a valid command that has not expired', () => {
    expect(readOpenCommand(command, NOW)).toEqual({
      kind: 'command',
      command,
    });
  });

  it('marks a command at or after expiresAt as expired', () => {
    expect(readOpenCommand(command, NOW + 15_000)).toEqual({
      kind: 'expired',
      command,
    });
  });

  it.each([
    ['not an object', 'open'],
    ['null', null],
    ['an eventId that is not a UUID', { ...command, eventId: 'abc' }],
    ['a gateId that is not a UUID', { ...command, gateId: 42 }],
    ['an unknown direction', { ...command, direction: 'sideways' }],
    ['a missing expiresAt', { ...command, expiresAt: undefined }],
    ['an expiresAt in seconds as a string', { ...command, expiresAt: '17' }],
    ['a fractional expiresAt', { ...command, expiresAt: NOW + 0.5 }],
  ])('rejects %s', (_, payload) => {
    expect(readOpenCommand(payload, NOW)).toEqual({ kind: 'invalid' });
  });
});
