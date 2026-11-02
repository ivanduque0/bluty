import { execFileSync } from 'node:child_process';
import { randomUUID } from 'node:crypto';
import { existsSync, readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { SimulatedController } from './simulated-controller.js';
import {
  parseSimulatorArgs,
  SimulatorUsageError,
  USAGE,
} from './simulator-args.js';

/**
 * A controller without hardware, against the local broker (docker/mosquitto):
 *   npm run device:simulate -- --controller <uuid> [options]
 *   npm run device:simulate -- ble-open --controller <uuid> --gate <uuid> --membership <uuid> --device <id>
 * See USAGE in simulator-args.ts and the backend README.
 */

// The same depth from src/ and dist/: backend/{src,dist}/devices/simulator/.
const MOSQUITTO = fileURLToPath(
  new URL('../../../../docker/mosquitto/', import.meta.url),
);
const CERTS = `${MOSQUITTO}certs`;

async function main(): Promise<void> {
  const command = parseSimulatorArgs(process.argv.slice(2));
  if (command.kind === 'help') {
    console.log(USAGE);
    return;
  }
  const certificates = certificatesOf(command.controllerId);

  if (command.kind === 'ble-open') {
    // Its own client id: taking over the controller's would kick a running simulator off
    // and publish its Last Will. The broker's ACLs go by the certificate's CN, not the id.
    const controller = await connect(command.brokerUrl, () =>
      SimulatedController.connect({
        controllerId: command.controllerId,
        brokerUrl: command.brokerUrl,
        ...certificates,
        clientId: `${command.controllerId}-ble-${randomUUID().slice(0, 8)}`,
        listen: false,
      }),
    );
    await controller.reportBleOpening(
      {
        eventId: randomUUID(),
        gateId: command.gateId,
        membershipId: command.membershipId,
        deviceIdentifier: command.deviceIdentifier,
        direction: command.direction,
        occurredAt: new Date(),
      },
      command.fail,
    );
    await controller.stop({ graceful: true });
    return;
  }

  const controller = await connect(command.brokerUrl, () =>
    SimulatedController.connect({
      controllerId: command.controllerId,
      brokerUrl: command.brokerUrl,
      ...certificates,
      heartbeatIntervalMs: command.heartbeatSeconds * 1000,
      firmware: command.firmware,
      rssi: command.rssi,
      fail: command.fail,
      reply: command.reply,
      replyDelayMs: command.delayMs,
      log: (message) => console.log(`${new Date().toISOString()} ${message}`),
    }),
  );
  console.log(
    `Controller ${command.controllerId} online at ${command.brokerUrl}; Ctrl+C drops it (Last Will)`,
  );
  // As if it lost power: no DISCONNECT, so the broker publishes the Last Will and the CMS
  // shows the controller offline at once.
  const unplug = () => {
    controller.stop({ graceful: false }).then(
      () => process.exit(0),
      () => process.exit(1),
    );
  };
  process.once('SIGINT', unplug);
  process.once('SIGTERM', unplug);
}

/** The CA and the controller's certificate, created with certs.sh when it's missing. */
function certificatesOf(controllerId: string) {
  if (!existsSync(`${CERTS}/ca.crt`)) {
    throw new Error(
      `No local CA in ${CERTS}: run docker/mosquitto/certs.sh init first`,
    );
  }
  if (!existsSync(`${CERTS}/${controllerId}.crt`)) {
    execFileSync(`${MOSQUITTO}certs.sh`, ['client', controllerId], {
      stdio: 'inherit',
    });
  }
  return {
    ca: readFileSync(`${CERTS}/ca.crt`, 'utf8'),
    cert: readFileSync(`${CERTS}/${controllerId}.crt`, 'utf8'),
    key: readFileSync(`${CERTS}/${controllerId}.key`, 'utf8'),
  };
}

async function connect(
  brokerUrl: string,
  open: () => Promise<SimulatedController>,
): Promise<SimulatedController> {
  try {
    return await open();
  } catch (error) {
    throw new Error(
      `Couldn't connect to the broker at ${brokerUrl} (${reasonOf(error)}). Is it running? docker compose up -d mosquitto`,
    );
  }
}

/** Node reports a refused localhost as an AggregateError (IPv6 and IPv4) with no message. */
function reasonOf(error: unknown): string {
  if (error instanceof AggregateError && error.errors.length > 0) {
    return reasonOf(error.errors[0]);
  }
  if (error instanceof Error) {
    const code = (error as NodeJS.ErrnoException).code;
    return error.message || code || error.name;
  }
  return String(error);
}

main().catch((error: unknown) => {
  console.error(error instanceof Error ? error.message : error);
  if (error instanceof SimulatorUsageError) console.error(`\n${USAGE}`);
  process.exit(1);
});
