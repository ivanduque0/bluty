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
import {
  MQTT_OPTIONS,
  MqttConnection,
} from '../src/shared/infrastructure/mqtt/mqtt-connection.js';
import { controllerTopics } from '../src/shared/infrastructure/mqtt/topics.js';
import { PrismaService } from '../src/shared/infrastructure/prisma/prisma.service.js';
import { loginAs, resetDatabase, seedCmsUser } from './utils/test-app.js';

// The whole app, connected to the local broker (docker compose up -d mosquitto); the
// controller is a plain MQTT client with its own certificate, as the firmware will be.
const BROKER_URL = 'mqtts://localhost:8883';
const MOSQUITTO = resolve(__dirname, '../../docker/mosquitto');
// Fixed: a controller's certificate CN is its id.
const CONTROLLER_ID = '0e2e0000-0000-4000-8000-000000000001';

const certs = (name: string) => ({
  ca: readFileSync(`${MOSQUITTO}/certs/ca.crt`, 'utf8'),
  cert: readFileSync(`${MOSQUITTO}/certs/${name}.crt`, 'utf8'),
  key: readFileSync(`${MOSQUITTO}/certs/${name}.key`, 'utf8'),
});

describe('Access events from controllers over MQTT (e2e)', () => {
  let app: INestApplication;
  let prisma: PrismaService;
  let controller: MqttClient;
  let cmsToken: string;
  let contractId: string;
  let gateId: string;
  let otherGateId: string;
  let membershipId: string;
  let mariaToken: string;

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
        clientId: `bluty-backend-e2e-events-${process.pid}`,
        sessionExpirySeconds: 0,
      })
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
    otherGateId = (await created(`${contract}/gates`, { name: 'Side door' }))
      .id;
    const unitId = (await created(`${contract}/units`, { label: 'Apt 4B' })).id;
    membershipId = (
      await created(`${contract}/units/${unitId}/members`, {
        fullName: 'María Gómez',
        phone: '04121234567',
        role: 'employee',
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

    // The controller drives the main gate only: an actuator on it, linked to the controller.
    await prisma.controller.create({
      data: {
        id: CONTROLLER_ID,
        contractId,
        name: 'Lobby',
        ipAddress: '192.168.1.10',
        bleName: 'BLUTY-E2E',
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
      () => expect(app.get(MqttConnection).connected).toBe(true),
      { timeout: 5_000 },
    );
    controller = await connectAsync(BROKER_URL, {
      ...certs(CONTROLLER_ID),
      protocolVersion: 5,
      clientId: CONTROLLER_ID,
      reconnectPeriod: 0,
    });
  });

  afterEach(async () => {
    await controller.endAsync(true);
    await app.close();
  });

  const occurredAt = Date.now() - 60_000;
  /** As the controller publishes it: the fields of the app's signed BLE command. */
  const report = (overrides: object = {}) => ({
    eventId: randomUUID(),
    gateId,
    membershipId,
    deviceIdentifier: 'maria-android-id',
    direction: 'entry',
    occurredAt,
    result: 'granted',
    ...overrides,
  });
  const publish = (payload: object) =>
    controller.publishAsync(
      controllerTopics(CONTROLLER_ID).accessEvents,
      JSON.stringify(payload),
      { qos: 1 },
    );
  const stored = (id: string) =>
    prisma.accessEvent.findUnique({ where: { id } });
  /** Publishes until stored: the API's subscription may still be on its way. */
  async function publishUntilStored(payload: { eventId: string }) {
    await vi.waitFor(
      async () => {
        await publish(payload);
        expect(await stored(payload.eventId)).not.toBeNull();
      },
      { timeout: 5_000, interval: 200 },
    );
  }
  const uploadFromApp = (event: object) =>
    http()
      .post('/app/events/batch')
      .set('Authorization', `Bearer ${mariaToken}`)
      .set('X-Device-Identifier', 'maria-android-id')
      .send({ events: [event] })
      .expect(200);
  const appEvent = (eventId: string) => ({
    eventId,
    gateId,
    membershipId,
    direction: 'entry',
    result: 'failed',
    reason: 'timeout',
    occurredAt: new Date(occurredAt).toISOString(),
    snapshot: {
      userFullName: 'María G.',
      userPhone: '+584121234567',
      unitLabel: '4B',
      contractName: 'Torres',
      gateName: 'Main',
    },
  });

  it("stores an opening only the controller reported, with the backend's names, in the CMS log", async () => {
    const event = report();

    await publishUntilStored(event);

    expect(await stored(event.eventId)).toMatchObject({
      channel: 'ble',
      result: 'granted',
      reason: null,
      direction: 'entry',
      occurredAt: new Date(occurredAt),
      deviceIdentifier: 'maria-android-id',
      reportedByApp: false,
      reportedByDevice: true,
      snapshotFromApp: false,
      userFullName: 'María Gómez',
      userPhone: '+584121234567',
      unitLabel: 'Apt 4B',
      contractName: 'Torres del Parque',
      gateName: 'Main gate',
    });
    const log = await http()
      .get(`/cms/contracts/${contractId}/events`)
      .set('Authorization', `Bearer ${cmsToken}`)
      .expect(200);
    expect(log.body.items).toEqual([
      expect.objectContaining({ id: event.eventId, result: 'granted' }),
    ]);
  });

  it("when the app reports it later, the app's result, reason and names win", async () => {
    const event = report();
    await publishUntilStored(event);

    const upload = await uploadFromApp(appEvent(event.eventId));

    expect(upload.body.results).toEqual([
      { eventId: event.eventId, status: 'duplicate' },
    ]);
    expect(await stored(event.eventId)).toMatchObject({
      result: 'failed',
      reason: 'timeout',
      reportedByApp: true,
      reportedByDevice: true,
      snapshotFromApp: true,
      userFullName: 'María G.',
      gateName: 'Main',
    });
  });

  it('when the app reported first, the controller only marks that it reported too', async () => {
    const eventId = randomUUID();
    await uploadFromApp(appEvent(eventId));

    await vi.waitFor(
      async () => {
        await publish(
          report({ eventId, result: 'failed', reason: 'actuator_rejected' }),
        );
        expect((await stored(eventId))?.reportedByDevice).toBe(true);
      },
      { timeout: 5_000, interval: 200 },
    );

    expect(await stored(eventId)).toMatchObject({
      result: 'failed',
      reason: 'timeout',
      reportedByApp: true,
      userFullName: 'María G.',
    });
  });

  it('ignores a report for a gate the controller does not drive', async () => {
    // First a valid one, so the API's subscription is in place.
    await publishUntilStored(report());
    const foreign = report({ gateId: otherGateId });
    const marker = report();

    await publish(foreign);
    // Handled in order: once the marker is stored, the foreign one has been handled too.
    await publishUntilStored(marker);

    expect(await stored(foreign.eventId)).toBeNull();
  });

  it('stores BLE reports as before next to remote opening reports, which it leaves alone', async () => {
    await publishUntilStored(report());
    // A remote report has no membership or device: as a BLE event it would be invalid.
    const remote = {
      eventId: randomUUID(),
      channel: 'remote',
      gateId,
      result: 'granted',
      reason: null,
    };
    const ble = report();

    await publish(remote);
    await publishUntilStored(ble);

    expect(await stored(remote.eventId)).toBeNull();
    expect(await stored(ble.eventId)).toMatchObject({
      channel: 'ble',
      result: 'granted',
      reportedByDevice: true,
    });
  });

  it('never overwrites an event of another member with the same id', async () => {
    const original = report();
    await publishUntilStored(original);
    const unitId = (
      await prisma.membership.findUniqueOrThrow({ where: { id: membershipId } })
    ).unitId;
    const pedro = await created(
      `/cms/contracts/${contractId}/units/${unitId}/members`,
      { fullName: 'Pedro Pérez', phone: '04129876543', role: 'secondary' },
    );

    await publish({
      ...original,
      membershipId: pedro.id,
      result: 'failed',
      reason: 'actuator_rejected',
    });
    await publishUntilStored(report());

    expect(await stored(original.eventId)).toMatchObject({
      membershipId,
      result: 'granted',
      userFullName: 'María Gómez',
    });
  });

  it('never touches a remote opening with the same id, even of the same member and gate', async () => {
    const original = report();
    const remote = await prisma.accessEvent.create({
      data: {
        id: original.eventId,
        gateId,
        membershipId,
        channel: 'remote',
        direction: 'entry',
        result: 'failed',
        reason: 'controller_timeout',
        occurredAt: new Date(occurredAt),
        reportedByApp: true,
        userFullName: 'María Gómez',
        userFullNameNormalized: 'maria gomez',
        userPhone: '+584121234567',
        deviceIdentifier: 'maria-android-id',
        unitLabel: 'Apt 4B',
        contractName: 'Torres del Parque',
        gateName: 'Main gate',
      },
    });

    await publish(original);
    await publishUntilStored(report());

    expect(await stored(original.eventId)).toEqual(remote);
  });
});
