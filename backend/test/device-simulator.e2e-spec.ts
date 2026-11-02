import { execFileSync } from 'node:child_process';
import { randomUUID } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import type { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { AppModule } from '../src/app.module.js';
import { configureApp } from '../src/app.setup.js';
import {
  SimulatedController,
  type SimulatedControllerOptions,
} from '../src/devices/simulator/simulated-controller.js';
import { PendingOpenings } from '../src/remote-opening/application/ports/pending-openings.js';
import { REMOTE_OPENING_TIMEOUT_MS } from '../src/remote-opening/application/use-cases/open-gate.use-case.js';
import { RedisPendingOpenings } from '../src/remote-opening/infrastructure/redis-pending-openings.js';
import {
  MQTT_OPTIONS,
  MqttConnection,
} from '../src/shared/infrastructure/mqtt/mqtt-connection.js';
import { PrismaService } from '../src/shared/infrastructure/prisma/prisma.service.js';
import { loginAs, resetDatabase, seedCmsUser } from './utils/test-app.js';

// The simulator that demos use, against the whole app, the local broker and Redis (docker
// compose up -d mosquitto redis): what it publishes must be what the backend understands.
const BROKER_URL = 'mqtts://localhost:8883';
const REDIS_URL = 'redis://localhost:6379';
const MOSQUITTO = resolve(__dirname, '../../docker/mosquitto');
// Fixed: a controller's certificate CN is its id.
const CONTROLLER_ID = '0e2e0000-0000-4000-8000-000000000003';
// Short, so the timeout cases don't take 15 s.
const TIMEOUT_MS = 1_500;

const certs = (name: string) => ({
  ca: readFileSync(`${MOSQUITTO}/certs/ca.crt`, 'utf8'),
  cert: readFileSync(`${MOSQUITTO}/certs/${name}.crt`, 'utf8'),
  key: readFileSync(`${MOSQUITTO}/certs/${name}.key`, 'utf8'),
});

describe('Simulated controller against the app (e2e)', () => {
  let app: INestApplication;
  let prisma: PrismaService;
  let gateId: string;
  let membershipId: string;
  let mariaToken: string;
  let running: SimulatedController[];

  const http = () => request(app.getHttpServer());

  beforeAll(() => {
    execFileSync(`${MOSQUITTO}/certs.sh`, ['client', CONTROLLER_ID]);
  });

  beforeEach(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] })
      .overrideProvider(MQTT_OPTIONS)
      .useValue({
        url: BROKER_URL,
        ...certs('bluty-backend'),
        clientId: `bluty-backend-e2e-simulator-${process.pid}`,
        sessionExpirySeconds: 0,
      })
      // Not the API's own channel, so a running API never sees these tests' replies.
      .overrideProvider(PendingOpenings)
      .useFactory({
        factory: () =>
          new RedisPendingOpenings(
            REDIS_URL,
            `bluty:opening-replies:e2e-simulator-${process.pid}`,
          ),
      })
      .overrideProvider(REMOTE_OPENING_TIMEOUT_MS)
      .useValue(TIMEOUT_MS)
      .compile();
    app = configureApp(moduleRef.createNestApplication());
    await app.init();
    prisma = app.get(PrismaService);
    await resetDatabase(prisma);
    running = [];

    const staff = await seedCmsUser({ app, prisma }, 'staff');
    const cmsToken = (await loginAs({ app, prisma }, staff)).accessToken;
    const created = async (path: string, body: object) =>
      (
        await http()
          .post(path)
          .set('Authorization', `Bearer ${cmsToken}`)
          .send(body)
          .expect(201)
      ).body as { id: string };
    const contractId = (
      await created('/cms/contracts', {
        name: 'Torres del Parque',
        timezone: 'America/Caracas',
      })
    ).id;
    const contract = `/cms/contracts/${contractId}`;
    gateId = (await created(`${contract}/gates`, { name: 'Main gate' })).id;
    const unitId = (await created(`${contract}/units`, { label: 'Apt 4B' })).id;
    membershipId = (
      await created(`${contract}/units/${unitId}/members`, {
        fullName: 'María Gómez',
        phone: '04121234567',
        role: 'primary',
      })
    ).id;
    mariaToken = (
      await http()
        .post('/app/auth/login')
        .send({
          phone: '04121234567',
          deviceIdentifier: 'maria-android-id',
          platform: 'android',
        })
        .expect(200)
    ).body.accessToken as string;

    // Starts offline (the default): only the simulator's heartbeat brings it online.
    await prisma.controller.create({
      data: {
        id: CONTROLLER_ID,
        contractId,
        name: 'Lobby',
        ipAddress: '192.168.1.10',
        bleName: 'BLUTY-E2E-SIM',
        connectivity: 'online',
        secretEncrypted: 'not-used-here',
      },
    });
    const actuator = await prisma.actuator.create({
      data: { contractId, gateId, ipAddress: '192.168.1.20' },
    });
    await prisma.controllerActuator.create({
      data: {
        controllerId: CONTROLLER_ID,
        actuatorId: actuator.id,
        localKeyEncrypted: 'not-used-here',
      },
    });

    await vi.waitFor(
      () => {
        expect(app.get(MqttConnection).connected).toBe(true);
        expect(
          (app.get(PendingOpenings) as RedisPendingOpenings).listening,
        ).toBe(true);
      },
      { timeout: 5_000 },
    );
  });

  afterEach(async () => {
    await Promise.all(running.map((c) => c.stop({ graceful: true })));
    await app.close();
  });

  const controller = () =>
    prisma.controller.findUniqueOrThrow({ where: { id: CONTROLLER_ID } });
  const stored = (id: string) =>
    prisma.accessEvent.findUnique({ where: { id } });

  async function start(
    options: Partial<SimulatedControllerOptions> = {},
  ): Promise<SimulatedController> {
    const simulator = await SimulatedController.connect({
      controllerId: CONTROLLER_ID,
      brokerUrl: BROKER_URL,
      ...certs(CONTROLLER_ID),
      log: () => {},
      ...options,
    });
    running.push(simulator);
    return simulator;
  }

  /**
   * Heartbeats until the API has handled one, then a BLE report until it's stored: the API's
   * subscriptions may still be on their way when the simulator's first heartbeat goes out.
   */
  async function untilListened(simulator: SimulatedController) {
    await vi.waitFor(
      async () => {
        await simulator.heartbeat();
        expect((await controller()).status).toBe('online');
      },
      { timeout: 5_000, interval: 200 },
    );
    const eventId = randomUUID();
    await vi.waitFor(
      async () => {
        await simulator.reportBleOpening(bleOpening(eventId));
        expect(await stored(eventId)).not.toBeNull();
      },
      { timeout: 5_000, interval: 200 },
    );
  }

  const bleOpening = (eventId: string) => ({
    eventId,
    gateId,
    membershipId,
    deviceIdentifier: 'maria-android-id',
    direction: 'entry' as const,
    occurredAt: new Date(Date.now() - 60_000),
  });

  const open = (eventId: string) =>
    http()
      .post(`/app/gates/${gateId}/open`)
      .set('Authorization', `Bearer ${mariaToken}`)
      .set('X-Device-Identifier', 'maria-android-id')
      .send({ eventId, membershipId, direction: 'entry' })
      .expect(200);

  it('its heartbeat marks the controller online, with its firmware and RSSI', async () => {
    const simulator = await start({ firmware: '9.9.9-sim', rssi: -70 });

    await untilListened(simulator);

    expect(await controller()).toMatchObject({
      status: 'online',
      firmwareVersion: '9.9.9-sim',
      rssi: -70,
    });
  });

  it('answers a remote opening with granted', async () => {
    await untilListened(await start());
    const eventId = randomUUID();

    const response = await open(eventId);

    expect(response.body).toEqual({ eventId, result: 'granted', reason: null });
    expect(await stored(eventId)).toMatchObject({
      channel: 'remote',
      result: 'granted',
      reportedByDevice: true,
    });
  });

  it('answers with the configured actuator failure', async () => {
    await untilListened(await start({ fail: 'actuator_rejected' }));
    const eventId = randomUUID();

    const response = await open(eventId);

    expect(response.body).toEqual({
      eventId,
      result: 'failed',
      reason: 'actuator_rejected',
    });
  });

  it('without a reply the opening ends in controller_timeout', async () => {
    await untilListened(await start({ reply: false }));
    const eventId = randomUUID();

    const response = await open(eventId);

    expect(response.body).toEqual({
      eventId,
      result: 'failed',
      reason: 'controller_timeout',
    });
    expect((await stored(eventId))?.reportedByDevice).toBe(false);
  });

  it('a reply delayed past the wait times out, then turns granted', async () => {
    await untilListened(await start({ replyDelayMs: TIMEOUT_MS + 500 }));
    const eventId = randomUUID();

    const response = await open(eventId);

    expect(response.body.reason).toBe('controller_timeout');
    await vi.waitFor(
      async () =>
        expect(await stored(eventId)).toMatchObject({
          result: 'granted',
          reportedByDevice: true,
        }),
      { timeout: 5_000, interval: 100 },
    );
  });

  it('stopped without a DISCONNECT, its Last Will marks it offline', async () => {
    const simulator = await start();
    await untilListened(simulator);

    await simulator.stop({ graceful: false });

    await vi.waitFor(
      async () => expect((await controller()).status).toBe('offline'),
      { timeout: 5_000, interval: 200 },
    );
  });

  it('a graceful stop sends no Last Will', async () => {
    const simulator = await start();
    await untilListened(simulator);

    await simulator.stop({ graceful: true });
    // A second client's report, handled after anything the broker sent for the first one.
    const witness = await start({ listen: false, clientId: randomUUID() });
    const eventId = randomUUID();
    await witness.reportBleOpening(bleOpening(eventId));
    await vi.waitFor(async () => expect(await stored(eventId)).not.toBeNull());

    expect((await controller()).status).toBe('online');
  });

  it('a BLE report is stored as the controller reported it', async () => {
    const simulator = await start({ listen: false, clientId: randomUUID() });
    const eventId = randomUUID();

    await vi.waitFor(
      async () => {
        await simulator.reportBleOpening(
          { ...bleOpening(eventId), direction: 'exit' },
          'actuator_unreachable',
        );
        expect(await stored(eventId)).not.toBeNull();
      },
      { timeout: 5_000, interval: 200 },
    );

    expect(await stored(eventId)).toMatchObject({
      channel: 'ble',
      gateId,
      membershipId,
      direction: 'exit',
      result: 'failed',
      reason: 'actuator_unreachable',
      reportedByDevice: true,
      reportedByApp: false,
    });
  });
});
