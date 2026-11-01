import { execFileSync } from 'node:child_process';
import { randomUUID } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import type { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { connectAsync, type MqttClient } from 'mqtt';
import request from 'supertest';
import { AppModule } from '../src/app.module.js';
import { configureApp } from '../src/app.setup.js';
import { PendingOpenings } from '../src/remote-opening/application/ports/pending-openings.js';
import { REMOTE_OPENING_TIMEOUT_MS } from '../src/remote-opening/application/use-cases/open-gate.use-case.js';
import { RedisPendingOpenings } from '../src/remote-opening/infrastructure/redis-pending-openings.js';
import {
  MQTT_OPTIONS,
  MqttConnection,
} from '../src/shared/infrastructure/mqtt/mqtt-connection.js';
import { controllerTopics } from '../src/shared/infrastructure/mqtt/topics.js';
import { PrismaService } from '../src/shared/infrastructure/prisma/prisma.service.js';
import { loginAs, resetDatabase, seedCmsUser } from './utils/test-app.js';

// The whole app, connected to the local broker and Redis (docker compose up -d mosquitto
// redis); the controller is a plain MQTT client with its own certificate, as the firmware
// will be.
const BROKER_URL = 'mqtts://localhost:8883';
const REDIS_URL = 'redis://localhost:6379';
const MOSQUITTO = resolve(__dirname, '../../docker/mosquitto');
// Fixed: a controller's certificate CN is its id.
const CONTROLLER_ID = '0e2e0000-0000-4000-8000-000000000002';
// Short, so the timeout cases don't take 15 s.
const TIMEOUT_MS = 1_500;

const certs = (name: string) => ({
  ca: readFileSync(`${MOSQUITTO}/certs/ca.crt`, 'utf8'),
  cert: readFileSync(`${MOSQUITTO}/certs/${name}.crt`, 'utf8'),
  key: readFileSync(`${MOSQUITTO}/certs/${name}.key`, 'utf8'),
});

interface OpenCommand {
  eventId: string;
  gateId: string;
  direction: string;
  expiresAt: number;
}

describe('Remote opening over HTTP, MQTT and Redis (e2e)', () => {
  let app: INestApplication;
  let prisma: PrismaService;
  let controller: MqttClient;
  let cmsToken: string;
  let contractId: string;
  let gateId: string;
  let unitId: string;
  let membershipId: string;
  let mariaToken: string;
  /** Every cmd/open the simulated controller received. */
  let commands: OpenCommand[];
  /** What the simulated controller answers to each command; null: it stays silent. */
  let answer: ((command: OpenCommand) => object) | null;

  const http = () => request(app.getHttpServer());
  const created = async (path: string, body: object) =>
    (
      await http()
        .post(path)
        .set('Authorization', `Bearer ${cmsToken}`)
        .send(body)
        .expect(201)
    ).body as { id: string };

  beforeAll(() => {
    execFileSync(`${MOSQUITTO}/certs.sh`, ['client', CONTROLLER_ID]);
  });

  beforeEach(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] })
      .overrideProvider(MQTT_OPTIONS)
      .useValue({
        url: BROKER_URL,
        ...certs('bluty-backend'),
        clientId: `bluty-backend-e2e-remote-${process.pid}`,
        sessionExpirySeconds: 0,
      })
      // Not the API's own channel, so a running API never sees these tests' replies.
      .overrideProvider(PendingOpenings)
      .useFactory({
        factory: () =>
          new RedisPendingOpenings(
            REDIS_URL,
            `bluty:opening-replies:e2e-remote-${process.pid}`,
          ),
      })
      .overrideProvider(REMOTE_OPENING_TIMEOUT_MS)
      .useValue(TIMEOUT_MS)
      .compile();
    app = configureApp(moduleRef.createNestApplication());
    await app.init();
    prisma = app.get(PrismaService);
    await resetDatabase(prisma);

    const staff = await seedCmsUser({ app, prisma }, 'staff');
    cmsToken = (await loginAs({ app, prisma }, staff)).accessToken;
    contractId = (
      await created('/cms/contracts', {
        name: 'Torres del Parque',
        timezone: 'America/Caracas',
      })
    ).id;
    const contract = `/cms/contracts/${contractId}`;
    gateId = (await created(`${contract}/gates`, { name: 'Main gate' })).id;
    unitId = (await created(`${contract}/units`, { label: 'Apt 4B' })).id;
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

    // The controller drives the main gate: an actuator on it, linked to the controller.
    await prisma.controller.create({
      data: {
        id: CONTROLLER_ID,
        contractId,
        name: 'Lobby',
        ipAddress: '192.168.1.10',
        bleName: 'BLUTY-E2E-REMOTE',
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

    commands = [];
    answer = (command) => ({
      eventId: command.eventId,
      channel: 'remote',
      gateId: command.gateId,
      result: 'granted',
      reason: null,
    });
    controller = await connectAsync(BROKER_URL, {
      ...certs(CONTROLLER_ID),
      protocolVersion: 5,
      clientId: CONTROLLER_ID,
      reconnectPeriod: 0,
    });
    controller.on('message', (topic, message) => {
      if (topic !== controllerTopics(CONTROLLER_ID).openCommand) return;
      const command = JSON.parse(message.toString()) as OpenCommand;
      commands.push(command);
      const reply = answer?.(command);
      if (reply) void report(reply);
    });
    await controller.subscribeAsync(
      controllerTopics(CONTROLLER_ID).openCommand,
      { qos: 1 },
    );
    await heartbeatUntilOnline();
    await accessEventsListened();
  });

  afterEach(async () => {
    await controller.endAsync(true);
    await app.close();
  });

  const report = (payload: object) =>
    controller.publishAsync(
      controllerTopics(CONTROLLER_ID).accessEvents,
      JSON.stringify(payload),
      { qos: 1 },
    );
  const stored = (id: string) =>
    prisma.accessEvent.findUnique({ where: { id } });

  /** Publishes until the API has handled it: its subscription may still be on its way. */
  async function heartbeatUntilOnline() {
    await vi.waitFor(
      async () => {
        await controller.publishAsync(
          controllerTopics(CONTROLLER_ID).status,
          JSON.stringify({ online: true }),
          { qos: 1 },
        );
        const { status } = await prisma.controller.findUniqueOrThrow({
          where: { id: CONTROLLER_ID },
        });
        expect(status).toBe('online');
      },
      { timeout: 5_000, interval: 200 },
    );
  }

  /**
   * A BLE report until it's stored: then the API's `events/access` subscription, which the
   * remote reports use too, is in place.
   */
  async function accessEventsListened() {
    const eventId = randomUUID();
    await vi.waitFor(
      async () => {
        await report({
          eventId,
          gateId,
          membershipId,
          deviceIdentifier: 'maria-android-id',
          direction: 'entry',
          occurredAt: Date.now() - 60_000,
          result: 'granted',
        });
        expect(await stored(eventId)).not.toBeNull();
      },
      { timeout: 5_000, interval: 200 },
    );
  }

  const open = (body: object = {}) =>
    http()
      .post(`/app/gates/${gateId}/open`)
      .set('Authorization', `Bearer ${mariaToken}`)
      .set('X-Device-Identifier', 'maria-android-id')
      .send({
        eventId: randomUUID(),
        membershipId,
        direction: 'entry',
        ...body,
      });

  it('opens the gate through its controller and logs it, visible in the CMS', async () => {
    const eventId = randomUUID();
    const before = Date.now();

    const response = await open({ eventId, direction: 'exit' }).expect(200);

    expect(response.body).toEqual({ eventId, result: 'granted', reason: null });
    expect(commands).toHaveLength(1);
    const [command] = commands;
    expect(command).toMatchObject({ eventId, gateId, direction: 'exit' });
    expect(command!.expiresAt).toBeGreaterThanOrEqual(before + TIMEOUT_MS);
    expect(command!.expiresAt).toBeLessThanOrEqual(Date.now() + TIMEOUT_MS);
    expect(await stored(eventId)).toMatchObject({
      channel: 'remote',
      gateId,
      membershipId,
      direction: 'exit',
      result: 'granted',
      reason: null,
      deviceIdentifier: 'maria-android-id',
      reportedByApp: true,
      reportedByDevice: true,
      snapshotFromApp: false,
      userFullName: 'María Gómez',
      unitLabel: 'Apt 4B',
      contractName: 'Torres del Parque',
      gateName: 'Main gate',
    });

    const log = await http()
      .get(`/cms/contracts/${contractId}/events`)
      .set('Authorization', `Bearer ${cmsToken}`)
      .expect(200);
    expect(log.body.items).toContainEqual(
      expect.objectContaining({
        id: eventId,
        channel: 'remote',
        result: 'granted',
      }),
    );
  });

  it('answers the failure the controller reports, with its reason', async () => {
    answer = (command) => ({
      eventId: command.eventId,
      channel: 'remote',
      gateId: command.gateId,
      result: 'failed',
      reason: 'actuator_unreachable',
    });
    const eventId = randomUUID();

    const response = await open({ eventId }).expect(200);

    expect(response.body).toEqual({
      eventId,
      result: 'failed',
      reason: 'actuator_unreachable',
    });
    expect(await stored(eventId)).toMatchObject({
      result: 'failed',
      reason: 'actuator_unreachable',
      reportedByDevice: true,
    });
  });

  it('denies a member whose remote opening is restricted, sending no command', async () => {
    await http()
      .put(
        `/cms/contracts/${contractId}/units/${unitId}/members/${membershipId}/restrictions/services/remote_open`,
      )
      .set('Authorization', `Bearer ${cmsToken}`)
      .expect((res) => expect(res.status).toBeLessThan(300));
    const eventId = randomUUID();

    const response = await open({ eventId }).expect(200);

    expect(response.body).toEqual({
      eventId,
      result: 'denied',
      reason: 'service_restricted',
    });
    expect(await stored(eventId)).toMatchObject({
      channel: 'remote',
      result: 'denied',
      reason: 'service_restricted',
    });
    // The API answered before sending anything; a granted one shows commands do arrive.
    await http()
      .delete(
        `/cms/contracts/${contractId}/units/${unitId}/members/${membershipId}/restrictions/services/remote_open`,
      )
      .set('Authorization', `Bearer ${cmsToken}`)
      .expect((res) => expect(res.status).toBeLessThan(300));
    const marker = randomUUID();
    await open({ eventId: marker }).expect(200);
    expect(commands.map((c) => c.eventId)).toEqual([marker]);
  });

  it('fails at once with controller_offline when the controller is offline', async () => {
    await prisma.controller.update({
      where: { id: CONTROLLER_ID },
      data: { status: 'offline' },
    });
    const eventId = randomUUID();
    const started = Date.now();

    const response = await open({ eventId }).expect(200);

    expect(response.body).toEqual({
      eventId,
      result: 'failed',
      reason: 'controller_offline',
    });
    expect(Date.now() - started).toBeLessThan(TIMEOUT_MS);
    expect(commands).toEqual([]);
    expect((await stored(eventId))?.reason).toBe('controller_offline');
  });

  it('times out without a reply, and a late granted report turns it into granted', async () => {
    answer = null;
    const eventId = randomUUID();

    const response = await open({ eventId }).expect(200);

    expect(response.body).toEqual({
      eventId,
      result: 'failed',
      reason: 'controller_timeout',
    });
    expect(commands.map((c) => c.eventId)).toEqual([eventId]);
    expect(await stored(eventId)).toMatchObject({
      result: 'failed',
      reason: 'controller_timeout',
      reportedByDevice: false,
    });

    await report({
      eventId,
      channel: 'remote',
      gateId,
      result: 'granted',
      reason: null,
    });

    await vi.waitFor(
      async () =>
        expect(await stored(eventId)).toMatchObject({
          result: 'granted',
          reason: null,
          reportedByDevice: true,
        }),
      { timeout: 5_000, interval: 100 },
    );
  });

  it('keeps controller_timeout when the late report is a failure', async () => {
    answer = null;
    const eventId = randomUUID();
    await open({ eventId }).expect(200);

    await report({
      eventId,
      channel: 'remote',
      gateId,
      result: 'failed',
      reason: 'actuator_rejected',
    });

    await vi.waitFor(
      async () => expect((await stored(eventId))?.reportedByDevice).toBe(true),
      { timeout: 5_000, interval: 100 },
    );
    expect(await stored(eventId)).toMatchObject({
      result: 'failed',
      reason: 'controller_timeout',
    });
  });

  it('answers a retry with the stored outcome, without a second command', async () => {
    const eventId = randomUUID();
    await open({ eventId }).expect(200);

    const retry = await open({ eventId }).expect(200);

    expect(retry.body).toEqual({ eventId, result: 'granted', reason: null });
    expect(commands).toHaveLength(1);
  });

  it('a retry while the first request waits gets the same reply, with one command', async () => {
    let replyNow: (() => void) | null = null;
    answer = (command) => {
      replyNow = () =>
        void report({
          eventId: command.eventId,
          channel: 'remote',
          gateId: command.gateId,
          result: 'granted',
          reason: null,
        });
      return null as unknown as object;
    };
    const eventId = randomUUID();

    const first = open({ eventId }).then((res) => res);
    await vi.waitFor(() => expect(replyNow).not.toBeNull());
    const retry = open({ eventId }).then((res) => res);
    // The retry is waiting too once it has read the provisional row.
    await new Promise((resolve) => setTimeout(resolve, 300));
    replyNow!();

    const [a, b] = await Promise.all([first, retry]);
    expect(a.body).toEqual({ eventId, result: 'granted', reason: null });
    expect(b.body).toEqual({ eventId, result: 'granted', reason: null });
    expect(commands).toHaveLength(1);
  });

  it('two requests with the same eventId at once send one command and get the same outcome', async () => {
    const eventId = randomUUID();

    const [a, b] = await Promise.all([
      open({ eventId }).expect(200),
      open({ eventId }).expect(200),
    ]);

    expect(a.body).toEqual({ eventId, result: 'granted', reason: null });
    expect(b.body).toEqual({ eventId, result: 'granted', reason: null });
    expect(commands).toHaveLength(1);
    expect(await prisma.accessEvent.count({ where: { id: eventId } })).toBe(1);
  });

  it("refuses another user's membership, recording nothing and sending no command", async () => {
    const pedro = await created(
      `/cms/contracts/${contractId}/units/${unitId}/members`,
      { fullName: 'Pedro Pérez', phone: '04129876543', role: 'secondary' },
    );
    const eventId = randomUUID();

    const response = await open({ eventId, membershipId: pedro.id }).expect(
      404,
    );

    expect(response.body.code).toBe('MEMBERSHIP_NOT_FOUND');
    expect(await stored(eventId)).toBeNull();
    expect(commands).toEqual([]);
  });

  it('refuses a gate of another contract, recording nothing', async () => {
    const quinta = await created('/cms/contracts', {
      name: 'Quinta Los Mangos',
      timezone: 'America/Caracas',
    });
    const foreignGate = await created(`/cms/contracts/${quinta.id}/gates`, {
      name: 'Garage',
    });
    const eventId = randomUUID();

    const response = await http()
      .post(`/app/gates/${foreignGate.id}/open`)
      .set('Authorization', `Bearer ${mariaToken}`)
      .set('X-Device-Identifier', 'maria-android-id')
      .send({ eventId, membershipId, direction: 'entry' })
      .expect(404);

    expect(response.body.code).toBe('GATE_NOT_FOUND');
    expect(await stored(eventId)).toBeNull();
    expect(commands).toEqual([]);
  });

  it('refuses an eventId already used for another gate or by a BLE event', async () => {
    const eventId = randomUUID();
    await open({ eventId }).expect(200);
    const sideDoor = await created(`/cms/contracts/${contractId}/gates`, {
      name: 'Side door',
    });
    const before = await stored(eventId);

    const otherGate = await http()
      .post(`/app/gates/${sideDoor.id}/open`)
      .set('Authorization', `Bearer ${mariaToken}`)
      .set('X-Device-Identifier', 'maria-android-id')
      .send({ eventId, membershipId, direction: 'entry' })
      .expect(409);
    expect(otherGate.body.code).toBe('EVENT_ID_TAKEN');
    expect(await stored(eventId)).toEqual(before);

    const ble = await prisma.accessEvent.findFirstOrThrow({
      where: { channel: 'ble' },
    });
    const bleEvent = await open({ eventId: ble.id }).expect(409);
    expect(bleEvent.body.code).toBe('EVENT_ID_TAKEN');
    expect(await stored(ble.id)).toEqual(ble);
    expect(commands.map((c) => c.eventId)).toEqual([eventId]);
  });

  it('requires the X-Device-Identifier header', async () => {
    await http()
      .post(`/app/gates/${gateId}/open`)
      .set('Authorization', `Bearer ${mariaToken}`)
      .send({ eventId: randomUUID(), membershipId, direction: 'entry' })
      .expect(400);
    expect(commands).toEqual([]);
  });
});
