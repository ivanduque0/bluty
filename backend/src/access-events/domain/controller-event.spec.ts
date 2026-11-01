import { describe, expect, it } from 'vitest';
import { parseControllerEvent } from './controller-event.js';

const EVENT_ID = '3d2f0d3e-8a3b-4f7e-9c1d-2b6a4e5f7a81';
const GATE_ID = '6f1c2b3a-4d5e-4f60-8a7b-9c0d1e2f3a4b';
const MEMBERSHIP_ID = '0b9e8d7c-6b5a-4493-8271-605f4e3d2c1b';

const valid = {
  eventId: EVENT_ID,
  gateId: GATE_ID,
  membershipId: MEMBERSHIP_ID,
  deviceIdentifier: '9774d56d682e549c',
  direction: 'entry',
  occurredAt: 1792473066221,
  result: 'granted',
};

describe('parseControllerEvent', () => {
  it('reads an opening the controller drove', () => {
    expect(parseControllerEvent(valid)).toEqual({
      id: EVENT_ID,
      gateId: GATE_ID,
      membershipId: MEMBERSHIP_ID,
      deviceIdentifier: '9774d56d682e549c',
      direction: 'entry',
      occurredAt: new Date(1792473066221),
      result: 'granted',
      reason: null,
    });
  });

  it('reads a failure with its reason', () => {
    expect(
      parseControllerEvent({
        ...valid,
        result: 'failed',
        reason: 'actuator_unreachable',
      }),
    ).toMatchObject({ result: 'failed', reason: 'actuator_unreachable' });
  });

  it('accepts an explicit null reason on a granted opening, and an iOS identifier', () => {
    expect(
      parseControllerEvent({
        ...valid,
        reason: null,
        deviceIdentifier: 'A1B2C3D4-E5F6-4A7B-8C9D-0E1F2A3B4C5D',
      }),
    ).toMatchObject({ reason: null });
  });

  it.each([
    ['not an object', 'event'],
    ['null', null],
    ['an event id that is not a UUID', { ...valid, eventId: 'e1' }],
    ['a missing gate', { ...valid, gateId: undefined }],
    ['a membership that is not a UUID', { ...valid, membershipId: 7 }],
    ['an empty device identifier', { ...valid, deviceIdentifier: '' }],
    [
      'a device identifier over 64 characters',
      { ...valid, deviceIdentifier: 'x'.repeat(65) },
    ],
    [
      'control characters in the identifier',
      { ...valid, deviceIdentifier: 'a\nb' },
    ],
    ['an unknown direction', { ...valid, direction: 'in' }],
    ['a time as text', { ...valid, occurredAt: '1792473066221' }],
    ['a fractional time', { ...valid, occurredAt: 1792473066221.5 }],
    ['a time before 1970', { ...valid, occurredAt: -1 }],
    [
      'a time past what a date can hold',
      { ...valid, occurredAt: Number.MAX_SAFE_INTEGER },
    ],
    [
      'a denied result: only the app decides that',
      { ...valid, result: 'denied' },
    ],
    [
      'a reason on a granted opening',
      { ...valid, reason: 'actuator_unreachable' },
    ],
    ['a failure without a reason', { ...valid, result: 'failed' }],
    ['an app reason', { ...valid, result: 'failed', reason: 'timeout' }],
  ])('rejects %s', (_case, payload) => {
    expect(parseControllerEvent(payload)).toBeNull();
  });
});
