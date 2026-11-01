import { execFileSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { connectAsync, type MqttClient } from 'mqtt';
import {
  MqttConnection,
  type MqttOptions,
} from '../src/shared/infrastructure/mqtt/mqtt-connection.js';
import {
  ALL_STATUS,
  controllerTopics,
} from '../src/shared/infrastructure/mqtt/topics.js';

// Runs against the local broker (docker compose up -d mosquitto), with the certificates
// from docker/mosquitto/certs.sh. The controller is a plain MQTT client with its own
// certificate, as the firmware will be.
const BROKER_URL = 'mqtts://localhost:8883';
const MOSQUITTO = resolve(__dirname, '../../docker/mosquitto');
const CONTROLLER_ID = 'e2e-controller';
const topics = controllerTopics(CONTROLLER_ID);

const certs = (name: string) => ({
  ca: readFileSync(`${MOSQUITTO}/certs/ca.crt`, 'utf8'),
  cert: readFileSync(`${MOSQUITTO}/certs/${name}.crt`, 'utf8'),
  key: readFileSync(`${MOSQUITTO}/certs/${name}.key`, 'utf8'),
});

function backendOptions(overrides: Partial<MqttOptions> = {}): MqttOptions {
  return {
    url: BROKER_URL,
    ...certs('bluty-backend'),
    // Not the API's own client id, so a running API isn't disconnected by these tests.
    clientId: `bluty-backend-e2e-${process.pid}`,
    sessionExpirySeconds: 0,
    ...overrides,
  };
}

interface Received {
  topic: string;
  payload: unknown;
}

describe('MqttConnection (against the local broker)', () => {
  const opened: MqttConnection[] = [];
  let controller: MqttClient;

  beforeAll(() => {
    execFileSync(`${MOSQUITTO}/certs.sh`, ['client', CONTROLLER_ID]);
  });

  beforeEach(async () => {
    controller = await connectAsync(BROKER_URL, {
      ...certs(CONTROLLER_ID),
      protocolVersion: 5,
      clientId: CONTROLLER_ID,
      reconnectPeriod: 0,
    });
  });

  afterEach(async () => {
    await controller.endAsync();
    await Promise.all(opened.splice(0).map((c) => c.onModuleDestroy()));
  });

  /** Opens the connection as the API does on bootstrap, once subscriptions are in place. */
  async function start(connection: MqttConnection): Promise<MqttConnection> {
    opened.push(connection);
    connection.onApplicationBootstrap();
    await vi.waitFor(() => expect(connection.connected).toBe(true), {
      timeout: 5_000,
    });
    return connection;
  }

  async function collecting(filter: string) {
    const connection = new MqttConnection(backendOptions());
    const received: Received[] = [];
    await connection.subscribe(filter, (topic, payload) => {
      received.push({ topic, payload });
    });
    await start(connection);
    return received;
  }

  it("hands a controller's JSON message to the handler of a matching filter", async () => {
    const received = await collecting(ALL_STATUS);

    await controller.publishAsync(topics.status, '{"firmware":"1.0.0"}', {
      qos: 1,
    });

    await vi.waitFor(() =>
      expect(received).toEqual([
        { topic: topics.status, payload: { firmware: '1.0.0' } },
      ]),
    );
  });

  it('sends a command to a controller as JSON', async () => {
    const commands: string[] = [];
    controller.on('message', (_topic, message) =>
      commands.push(message.toString()),
    );
    await controller.subscribeAsync(`bluty/${CONTROLLER_ID}/cmd/#`, {
      qos: 1,
    });
    const connection = await start(new MqttConnection(backendOptions()));

    await connection.publish(topics.openCommand, { eventId: 'e1' });

    await vi.waitFor(() => expect(commands).toEqual(['{"eventId":"e1"}']));
  });

  it('gets a message again after a restart if the API stopped while handling it', async () => {
    // A persistent session, as the API's: the broker keeps what wasn't acknowledged.
    const session = backendOptions({
      clientId: `bluty-backend-e2e-restart-${process.pid}`,
      sessionExpirySeconds: 60,
    });
    const first = new MqttConnection(session);
    let started = false;
    await first.subscribe(ALL_STATUS, () => {
      started = true;
      return new Promise<void>(() => undefined); // never finishes
    });
    await start(first);

    await controller.publishAsync(topics.status, '{"n":1}', { qos: 1 });
    await vi.waitFor(() => expect(started).toBe(true));
    // The API dies mid-handler: no clean shutdown, so nothing is acknowledged.
    (first as unknown as { client: MqttClient }).client.end(true);

    const second = new MqttConnection(session);
    const received: unknown[] = [];
    await second.subscribe(ALL_STATUS, (_topic, payload) => {
      received.push(payload);
    });
    await start(second);

    await vi.waitFor(() => expect(received).toEqual([{ n: 1 }]));
  });

  it('drops a message that is not JSON and keeps delivering the next ones', async () => {
    const received = await collecting(ALL_STATUS);

    await controller.publishAsync(topics.status, 'not json', { qos: 1 });
    await controller.publishAsync(topics.status, '{"n":2}', { qos: 1 });

    await vi.waitFor(() =>
      expect(received).toEqual([{ topic: topics.status, payload: { n: 2 } }]),
    );
  });

  it('starts with subscriptions while the broker is down, and keeps retrying', async () => {
    // Nothing listens on this port: every attempt fails, as with the broker still starting.
    const connection = new MqttConnection(
      backendOptions({ url: 'mqtts://localhost:18883' }),
    );
    opened.push(connection);
    await connection.subscribe(ALL_STATUS, () => undefined);

    connection.onApplicationBootstrap();
    // Two attempts fail (one now, one after the 5 s retry) without crashing the process.
    await new Promise((wait) => setTimeout(wait, 6_000));

    expect(connection.connected).toBe(false);
  }, 10_000);

  it('keeps delivering after a handler fails', async () => {
    const connection = new MqttConnection(backendOptions());
    const received: unknown[] = [];
    await connection.subscribe(ALL_STATUS, (_topic, payload) => {
      received.push(payload);
      if (received.length === 1) throw new Error('handler failed');
    });
    await start(connection);

    await controller.publishAsync(topics.status, '{"n":1}', { qos: 1 });
    await controller.publishAsync(topics.status, '{"n":2}', { qos: 1 });

    await vi.waitFor(() => expect(received).toEqual([{ n: 1 }, { n: 2 }]));
  });
});
