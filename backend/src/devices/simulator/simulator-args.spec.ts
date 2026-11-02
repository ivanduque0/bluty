import { parseSimulatorArgs, SimulatorUsageError } from './simulator-args.js';

const CONTROLLER = '0e2e0000-0000-4000-8000-000000000003';
const GATE = '1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d';
const MEMBERSHIP = '9e8d7c6b-5a4f-4e3d-8c2b-1a0f9e8d7c6b';

describe('parseSimulatorArgs: run', () => {
  it('uses the defaults with only --controller', () => {
    expect(parseSimulatorArgs(['--controller', CONTROLLER])).toEqual({
      kind: 'run',
      controllerId: CONTROLLER,
      brokerUrl: 'mqtts://localhost:8883',
      heartbeatSeconds: 60,
      fail: null,
      reply: true,
      delayMs: 0,
      firmware: 'simulator-1.0.0',
      rssi: -60,
    });
  });

  it('reads every option', () => {
    expect(
      parseSimulatorArgs([
        '--controller',
        CONTROLLER,
        '--broker',
        'mqtts://mosquitto:8883',
        '--heartbeat',
        '5',
        '--fail',
        'actuator_unreachable',
        '--delay',
        '2500',
        '--firmware',
        '2.0.1',
        '--rssi',
        '-75',
      ]),
    ).toEqual({
      kind: 'run',
      controllerId: CONTROLLER,
      brokerUrl: 'mqtts://mosquitto:8883',
      heartbeatSeconds: 5,
      fail: 'actuator_unreachable',
      reply: true,
      delayMs: 2500,
      firmware: '2.0.1',
      rssi: -75,
    });
  });

  it('--no-reply stays silent', () => {
    expect(
      parseSimulatorArgs(['--controller', CONTROLLER, '--no-reply']),
    ).toMatchObject({ reply: false, fail: null });
  });

  it('--help asks for the usage', () => {
    expect(parseSimulatorArgs(['--help'])).toEqual({ kind: 'help' });
  });

  it.each([
    ['no --controller', [], /--controller/],
    ['a controller id that is not a UUID', ['--controller', 'ctrl-a'], /UUID/],
    [
      'a broker that is not mqtts://',
      ['--controller', CONTROLLER, '--broker', 'mqtt://localhost:1883'],
      /mqtts:\/\//,
    ],
    [
      'a heartbeat of zero seconds',
      ['--controller', CONTROLLER, '--heartbeat', '0'],
      /--heartbeat/,
    ],
    [
      'a heartbeat that is not a number',
      ['--controller', CONTROLLER, '--heartbeat', 'often'],
      /--heartbeat/,
    ],
    [
      'an unknown failure reason',
      ['--controller', CONTROLLER, '--fail', 'jammed'],
      /actuator_unreachable\|actuator_rejected/,
    ],
    [
      '--fail with --no-reply',
      ['--controller', CONTROLLER, '--fail', 'actuator_rejected', '--no-reply'],
      /--no-reply/,
    ],
    [
      'a negative delay',
      ['--controller', CONTROLLER, '--delay', '-1'],
      /--delay/,
    ],
    [
      'a firmware version over 32 characters',
      ['--controller', CONTROLLER, '--firmware', 'x'.repeat(33)],
      /--firmware/,
    ],
    ['an RSSI above 0', ['--controller', CONTROLLER, '--rssi', '5'], /--rssi/],
    ['an unknown option', ['--controller', CONTROLLER, '--gate', GATE], /gate/],
  ])('refuses %s', (_, args, message) => {
    expect(() => parseSimulatorArgs(args)).toThrow(SimulatorUsageError);
    expect(() => parseSimulatorArgs(args)).toThrow(message);
  });
});

describe('parseSimulatorArgs: ble-open', () => {
  const required = [
    'ble-open',
    '--controller',
    CONTROLLER,
    '--gate',
    GATE,
    '--membership',
    MEMBERSHIP,
    '--device',
    'maria-android-id',
  ];

  it('defaults to a granted entry', () => {
    expect(parseSimulatorArgs(required)).toEqual({
      kind: 'ble-open',
      controllerId: CONTROLLER,
      brokerUrl: 'mqtts://localhost:8883',
      gateId: GATE,
      membershipId: MEMBERSHIP,
      deviceIdentifier: 'maria-android-id',
      direction: 'entry',
      fail: null,
    });
  });

  it('reads --direction, --fail and --broker', () => {
    expect(
      parseSimulatorArgs([
        ...required,
        '--direction',
        'exit',
        '--fail',
        'actuator_rejected',
        '--broker',
        'mqtts://mosquitto:8883',
      ]),
    ).toMatchObject({
      direction: 'exit',
      fail: 'actuator_rejected',
      brokerUrl: 'mqtts://mosquitto:8883',
    });
  });

  it.each([
    [
      'no --gate',
      required.filter((a) => a !== '--gate' && a !== GATE),
      /--gate/,
    ],
    [
      'a membership that is not a UUID',
      [...required.slice(0, 5), '--membership', 'x', '--device', 'd'],
      /--membership/,
    ],
    ['no --device', required.slice(0, 7), /--device/],
    ['an unknown direction', [...required, '--direction', 'in'], /entry\|exit/],
    ['a run-only option', [...required, '--heartbeat', '5'], /heartbeat/],
  ])('refuses %s', (_, args, message) => {
    expect(() => parseSimulatorArgs(args)).toThrow(SimulatorUsageError);
    expect(() => parseSimulatorArgs(args)).toThrow(message);
  });

  it('refuses an unknown subcommand', () => {
    expect(() =>
      parseSimulatorArgs(['open', '--controller', CONTROLLER]),
    ).toThrow(/Unknown command: open/);
  });
});
