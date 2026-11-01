import { execFileSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import type { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { connectAsync, type IClientOptions, type MqttClient } from 'mqtt';
import { AppModule } from '../src/app.module.js';
import { configureApp } from '../src/app.setup.js';
import {
  MQTT_OPTIONS,
  MqttConnection,
} from '../src/shared/infrastructure/mqtt/mqtt-connection.js';
import { controllerTopics } from '../src/shared/infrastructure/mqtt/topics.js';
import { PrismaService } from '../src/shared/infrastructure/prisma/prisma.service.js';
import request from 'supertest';
import { loginAs, resetDatabase, seedCmsUser } from './utils/test-app.js';

// The whole app, connected to the local broker (docker compose up -d mosquitto), and a
// controller that is a plain MQTT client with its own certificate, as the firmware will be.
const BROKER_URL = 'mqtts://localhost:8883';
const MOSQUITTO = resolve(__dirname, '../../docker/mosquitto');
// Fixed ids: a controller's certificate CN is its id.
const ONLINE_ID = '0e2e0000-0000-4000-8000-000000000001';
const BLE_ONLY_ID = '0e2e0000-0000-4000-8000-000000000002';

const certs = (name: string) => ({
  ca: readFileSync(`${MOSQUITTO}/certs/ca.crt`, 'utf8'),
  cert: readFileSync(`${MOSQUITTO}/certs/${name}.crt`, 'utf8'),
  key: readFileSync(`${MOSQUITTO}/certs/${name}.key`, 'utf8'),
});

describe('Controller status over MQTT (e2e)', () => {
  let app: INestApplication;
  let prisma: PrismaService;
  const controllers: MqttClient[] = [];

  beforeAll(() => {
    for (const id of [ONLINE_ID, BLE_ONLY_ID]) {
      execFileSync(`${MOSQUITTO}/certs.sh`, ['client', id]);
    }
  });

  beforeEach(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] })
      .overrideProvider(MQTT_OPTIONS)
      .useValue({
        url: BROKER_URL,
        ...certs('bluty-backend'),
        clientId: `bluty-backend-e2e-status-${process.pid}`,
        sessionExpirySeconds: 0,
      })
      .compile();
    app = configureApp(moduleRef.createNestApplication());
    await app.init();
    prisma = app.get(PrismaService);
    await resetDatabase(prisma);
    await seedControllers();
    const mqtt = app.get(MqttConnection);
    await vi.waitFor(() => expect(mqtt.connected).toBe(true), {
      timeout: 5_000,
    });
  });

  afterEach(async () => {
    await Promise.all(controllers.splice(0).map((c) => c.endAsync(true)));
    await app.close();
  });

  async function seedControllers() {
    const contract = await prisma.contract.create({
      data: { name: 'Status test', timezone: 'America/Caracas' },
    });
    for (const [id, connectivity, ip] of [
      [ONLINE_ID, 'online', '192.168.1.10'],
      [BLE_ONLY_ID, 'ble_only', '192.168.1.11'],
    ] as const) {
      await prisma.controller.create({
        data: {
          id,
          contractId: contract.id,
          name: `Controller ${ip}`,
          ipAddress: ip,
          bleName: `BLUTY-${ip}`,
          connectivity,
          secretEncrypted: 'not-used-here',
        },
      });
    }
  }

  async function connectController(
    id: string,
    options: IClientOptions = {},
  ): Promise<MqttClient> {
    const client = await connectAsync(BROKER_URL, {
      ...certs(id),
      protocolVersion: 5,
      clientId: id,
      reconnectPeriod: 0,
      ...options,
    });
    controllers.push(client);
    return client;
  }

  const stored = (id: string) =>
    prisma.controller.findUniqueOrThrow({
      where: { id },
      select: {
        status: true,
        lastSeenAt: true,
        firmwareVersion: true,
        rssi: true,
      },
    });

  /** Publishes until the API has handled it: its subscription may still be on its way. */
  async function heartbeatUntilOnline(client: MqttClient, id: string) {
    const heartbeat = JSON.stringify({
      online: true,
      firmware: '1.2.0',
      rssi: -61,
    });
    await vi.waitFor(
      async () => {
        await client.publishAsync(controllerTopics(id).status, heartbeat, {
          qos: 1,
        });
        expect((await stored(id)).status).toBe('online');
      },
      { timeout: 5_000, interval: 200 },
    );
  }

  it('marks a controller online with its firmware, signal and time from its heartbeat', async () => {
    const before = new Date();
    const controller = await connectController(ONLINE_ID);

    await heartbeatUntilOnline(controller, ONLINE_ID);

    const status = await stored(ONLINE_ID);
    expect(status).toMatchObject({ firmwareVersion: '1.2.0', rssi: -61 });
    expect(status.lastSeenAt!.getTime()).toBeGreaterThanOrEqual(
      before.getTime() - 1_000,
    );
  });

  it('marks it offline when it drops and the broker publishes its Last Will', async () => {
    const controller = await connectController(ONLINE_ID, {
      will: {
        topic: controllerTopics(ONLINE_ID).status,
        payload: Buffer.from('{"online":false}'),
        qos: 1,
        retain: false,
      },
    });
    await heartbeatUntilOnline(controller, ONLINE_ID);

    // Gone without a DISCONNECT, as when it loses power or Wi-Fi.
    controller.stream.destroy();

    await vi.waitFor(
      async () => expect((await stored(ONLINE_ID)).status).toBe('offline'),
      { timeout: 5_000, interval: 200 },
    );
  });

  it('ignores heartbeats from a ble_only controller and invalid reports', async () => {
    const online = await connectController(ONLINE_ID);
    const bleOnly = await connectController(BLE_ONLY_ID);
    // First the API's subscription is in place, so nothing below is missed.
    await heartbeatUntilOnline(online, ONLINE_ID);

    await bleOnly.publishAsync(
      controllerTopics(BLE_ONLY_ID).status,
      '{"online":true}',
      { qos: 1 },
    );
    // Would mark it offline if "false" as text were taken for the Last Will.
    await online.publishAsync(
      controllerTopics(ONLINE_ID).status,
      '{"online":"false"}',
      { qos: 1 },
    );
    // A later valid report: once it's handled, the two above have been too.
    await online.publishAsync(
      controllerTopics(ONLINE_ID).status,
      '{"online":true,"firmware":"1.3.0"}',
      { qos: 1 },
    );
    await vi.waitFor(
      async () =>
        expect((await stored(ONLINE_ID)).firmwareVersion).toBe('1.3.0'),
      { timeout: 5_000, interval: 200 },
    );

    expect((await stored(ONLINE_ID)).status).toBe('online');
    expect(await stored(BLE_ONLY_ID)).toMatchObject({
      status: 'offline',
      lastSeenAt: null,
    });
  });

  it('shows the status, last heartbeat and signal in the CMS controller list', async () => {
    const controller = await connectController(ONLINE_ID);
    await heartbeatUntilOnline(controller, ONLINE_ID);
    const admin = await seedCmsUser({ app, prisma }, 'super_admin');
    const { accessToken } = await loginAs({ app, prisma }, admin);
    const { contractId } = await prisma.controller.findUniqueOrThrow({
      where: { id: ONLINE_ID },
    });

    const response = await request(app.getHttpServer())
      .get(`/cms/contracts/${contractId}/controllers`)
      .set('Authorization', `Bearer ${accessToken}`)
      .expect(200);

    const listed = (response.body as { id: string }[]).find(
      (c) => c.id === ONLINE_ID,
    );
    expect(listed).toMatchObject({
      status: 'online',
      firmwareVersion: '1.2.0',
      rssi: -61,
    });
    expect(listed).toHaveProperty('lastSeenAt');
  });
});
