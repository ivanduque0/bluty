import { describe, expect, it } from 'vitest';
import { parseStatusReport, silenceCutoff } from './controller-status.js';

describe('parseStatusReport', () => {
  it('reads a heartbeat with its firmware version and signal strength', () => {
    expect(
      parseStatusReport({ online: true, firmware: '1.2.0', rssi: -61 }),
    ).toEqual({ online: true, firmwareVersion: '1.2.0', rssi: -61 });
  });

  it('reads a heartbeat without the optional fields', () => {
    expect(parseStatusReport({ online: true })).toEqual({
      online: true,
      firmwareVersion: null,
      rssi: null,
    });
  });

  it('reads the Last Will', () => {
    expect(parseStatusReport({ online: false })).toEqual({ online: false });
  });

  it.each([
    ['not an object', 'online'],
    ['an array', [true]],
    ['null', null],
    ['no online flag', { firmware: '1.0.0' }],
    ['a non-boolean online flag', { online: 'yes' }],
    ['a firmware version that is not text', { online: true, firmware: 1 }],
    ['an empty firmware version', { online: true, firmware: '' }],
    [
      'a firmware version over 32 characters',
      { online: true, firmware: 'x'.repeat(33) },
    ],
    ['control characters in the version', { online: true, firmware: '1.0\n' }],
    ['a fractional RSSI', { online: true, rssi: -60.5 }],
    ['a positive RSSI', { online: true, rssi: 5 }],
    ['an RSSI below -127', { online: true, rssi: -128 }],
  ])('rejects %s', (_case, payload) => {
    expect(parseStatusReport(payload)).toBeNull();
  });
});

describe('silenceCutoff', () => {
  it('is three missed 60-second heartbeats before now', () => {
    expect(silenceCutoff(new Date('2026-11-01T12:00:00Z'))).toEqual(
      new Date('2026-11-01T11:57:00Z'),
    );
  });
});
