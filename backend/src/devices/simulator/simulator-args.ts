import { parseArgs, type ParseArgsOptionsConfig } from 'node:util';
import {
  ACCESS_DIRECTIONS,
  type AccessDirection,
} from '../../access-events/domain/access-event.js';
import {
  CONTROLLER_FAILURE_REASONS,
  type ControllerFailureReason,
} from '../../access-events/domain/controller-event.js';
import { HEARTBEAT_INTERVAL_MS } from '../domain/controller-status.js';
import { DEFAULT_FIRMWARE, DEFAULT_RSSI } from './simulated-controller.js';

export type SimulatorCommand =
  | { kind: 'help' }
  | {
      kind: 'run';
      controllerId: string;
      brokerUrl: string;
      heartbeatSeconds: number;
      fail: ControllerFailureReason | null;
      reply: boolean;
      delayMs: number;
      firmware: string;
      rssi: number;
    }
  | {
      kind: 'ble-open';
      controllerId: string;
      brokerUrl: string;
      gateId: string;
      membershipId: string;
      deviceIdentifier: string;
      direction: AccessDirection;
      fail: ControllerFailureReason | null;
    };

export const USAGE = `Usage:
  npm run device:simulate -- --controller <uuid> [--broker mqtts://localhost:8883]
      [--heartbeat <seconds>] [--fail actuator_unreachable|actuator_rejected]
      [--no-reply] [--delay <ms>] [--firmware <version>] [--rssi <dBm>]
    Runs an online controller until Ctrl+C, which drops the connection so the broker
    publishes its Last Will.
  npm run device:simulate -- ble-open --controller <uuid> --gate <uuid>
      --membership <uuid> --device <identifier> [--direction entry|exit]
      [--fail actuator_unreachable|actuator_rejected] [--broker <url>]
    Publishes one BLE opening report and exits.`;

export class SimulatorUsageError extends Error {
  constructor(message: string) {
    super(message);
    this.name = 'SimulatorUsageError';
  }
}

const DEFAULT_BROKER = 'mqtts://localhost:8883';
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const FAIL_CHOICES = CONTROLLER_FAILURE_REASONS.join('|');

const COMMON = {
  controller: { type: 'string' },
  broker: { type: 'string' },
  fail: { type: 'string' },
} as const;

/** The command line of `npm run device:simulate`; throws SimulatorUsageError when wrong. */
export function parseSimulatorArgs(args: string[]): SimulatorCommand {
  const [first, ...rest] = args;
  if (first === 'ble-open') return parseBleOpen(rest);
  if (first !== undefined && !first.startsWith('-')) {
    throw new SimulatorUsageError(`Unknown command: ${first}`);
  }
  return parseRun(args);
}

function parseRun(args: string[]): SimulatorCommand {
  const { values } = parse(args, {
    ...COMMON,
    heartbeat: { type: 'string' },
    'no-reply': { type: 'boolean' },
    delay: { type: 'string' },
    firmware: { type: 'string' },
    rssi: { type: 'string' },
    help: { type: 'boolean' },
  });
  if (values.help) return { kind: 'help' };

  const fail = failureOf(values.fail);
  const reply = !values['no-reply'];
  if (fail && !reply) {
    throw new SimulatorUsageError('--fail and --no-reply exclude each other');
  }
  const heartbeatSeconds = integerOf(
    values.heartbeat,
    HEARTBEAT_INTERVAL_MS / 1000,
  );
  if (heartbeatSeconds === null || heartbeatSeconds < 1) {
    throw new SimulatorUsageError(
      '--heartbeat must be whole seconds, 1 or more',
    );
  }
  const delayMs = integerOf(values.delay, 0);
  if (delayMs === null || delayMs < 0) {
    throw new SimulatorUsageError(
      '--delay must be whole milliseconds, 0 or more',
    );
  }
  const firmware = values.firmware ?? DEFAULT_FIRMWARE;
  // What the backend accepts in a heartbeat (devices/domain/controller-status.ts).
  if (firmware.length > 32 || !/^[\x20-\x7e]+$/.test(firmware)) {
    throw new SimulatorUsageError(
      '--firmware must be 1 to 32 printable ASCII characters',
    );
  }
  const rssi = integerOf(values.rssi, DEFAULT_RSSI);
  if (rssi === null || rssi < -127 || rssi > 0) {
    throw new SimulatorUsageError('--rssi must be an integer from -127 to 0');
  }

  return {
    kind: 'run',
    controllerId: uuidOf('--controller', values.controller),
    brokerUrl: brokerOf(values.broker),
    heartbeatSeconds,
    fail,
    reply,
    delayMs,
    firmware,
    rssi,
  };
}

function parseBleOpen(args: string[]): SimulatorCommand {
  const { values } = parse(args, {
    ...COMMON,
    gate: { type: 'string' },
    membership: { type: 'string' },
    device: { type: 'string' },
    direction: { type: 'string' },
  });
  const direction = values.direction ?? 'entry';
  if (!(ACCESS_DIRECTIONS as readonly string[]).includes(direction)) {
    throw new SimulatorUsageError(
      `--direction must be ${ACCESS_DIRECTIONS.join('|')}`,
    );
  }
  if (!values.device) {
    throw new SimulatorUsageError('--device <identifier> is required');
  }
  return {
    kind: 'ble-open',
    controllerId: uuidOf('--controller', values.controller),
    brokerUrl: brokerOf(values.broker),
    gateId: uuidOf('--gate', values.gate),
    membershipId: uuidOf('--membership', values.membership),
    deviceIdentifier: values.device,
    direction: direction as AccessDirection,
    fail: failureOf(values.fail),
  };
}

function parse<O extends ParseArgsOptionsConfig>(args: string[], options: O) {
  // node:util takes "-75" for an option, but an RSSI is always negative: "--rssi -75"
  // becomes "--rssi=-75" before parsing.
  const joined: string[] = [];
  for (let i = 0; i < args.length; i++) {
    const arg = args[i]!;
    const next = args[i + 1];
    if (
      arg.startsWith('--') &&
      options[arg.slice(2)]?.type === 'string' &&
      next !== undefined &&
      /^-\d+$/.test(next)
    ) {
      joined.push(`${arg}=${next}`);
      i++;
    } else {
      joined.push(arg);
    }
  }
  try {
    return parseArgs({ args: joined, options, strict: true as const });
  } catch (error) {
    // node:util's messages already name the offending option.
    throw new SimulatorUsageError((error as Error).message);
  }
}

function uuidOf(option: string, value: string | undefined): string {
  if (value === undefined) {
    throw new SimulatorUsageError(`${option} <uuid> is required`);
  }
  if (!UUID.test(value)) {
    throw new SimulatorUsageError(`${option} must be a UUID, got "${value}"`);
  }
  return value.toLowerCase();
}

function brokerOf(value: string | undefined): string {
  const url = value ?? DEFAULT_BROKER;
  // The broker only listens on TLS (docker/mosquitto/README.md).
  if (!url.startsWith('mqtts://')) {
    throw new SimulatorUsageError(
      `--broker must be an mqtts:// URL, got "${url}"`,
    );
  }
  return url;
}

function failureOf(value: string | undefined): ControllerFailureReason | null {
  if (value === undefined) return null;
  if (!(CONTROLLER_FAILURE_REASONS as readonly string[]).includes(value)) {
    throw new SimulatorUsageError(`--fail must be ${FAIL_CHOICES}`);
  }
  return value as ControllerFailureReason;
}

/** The option as an integer, the fallback when absent, or null when it isn't one. */
function integerOf(value: string | undefined, fallback: number): number | null {
  if (value === undefined) return fallback;
  return /^-?\d+$/.test(value) ? Number(value) : null;
}
