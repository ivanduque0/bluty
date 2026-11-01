import { randomUUID } from 'node:crypto';
import request from 'supertest';
import {
  createTestApp,
  loginAs,
  resetDatabase,
  seedCmsUser,
  type TestContext,
} from './utils/test-app.js';

describe('Access events (e2e)', () => {
  let ctx: TestContext;
  let cmsToken: string;
  let mariaToken: string;
  let contract: string;
  let unit: string;
  let gateId: string;
  let mariaMembership: string;
  let pedroMembership: string;

  const http = () => request(ctx.app.getHttpServer());
  const cms = (req: request.Test) =>
    req.set('Authorization', `Bearer ${cmsToken}`);
  const created = async (req: request.Test, body: object) =>
    (await cms(req).send(body).expect(201)).body as { id: string };
  const appLogin = async (phone: string, deviceIdentifier: string) =>
    (
      await http()
        .post('/app/auth/login')
        .send({ phone, deviceIdentifier, platform: 'android' })
        .expect(200)
    ).body.accessToken as string;

  const event = (overrides: object = {}) => ({
    eventId: randomUUID(),
    gateId,
    membershipId: mariaMembership,
    direction: 'entry',
    result: 'granted',
    occurredAt: new Date(Date.now() - 60_000).toISOString(),
    snapshot: {
      userFullName: 'María Gómez',
      userPhone: '+584121234567',
      unitLabel: 'Apt 4B',
      contractName: 'Torres del Parque',
      gateName: 'Main gate',
    },
    ...overrides,
  });
  const upload = (
    events: object[],
    token = mariaToken,
    deviceIdentifier = 'maria-android-id',
  ) =>
    http()
      .post('/app/events/batch')
      .set('Authorization', `Bearer ${token}`)
      .set('X-Device-Identifier', deviceIdentifier)
      .send({ events });

  beforeEach(async () => {
    ctx = await createTestApp();
    await resetDatabase(ctx.prisma);
    const staff = await seedCmsUser(ctx, 'staff');
    cmsToken = (await loginAs(ctx, staff)).accessToken;

    contract = `/cms/contracts/${
      (
        await created(http().post('/cms/contracts'), {
          name: 'Torres del Parque',
          timezone: 'America/Caracas',
        })
      ).id
    }`;
    gateId = (
      await created(http().post(`${contract}/gates`), { name: 'Main gate' })
    ).id;
    unit = `${contract}/units/${
      (await created(http().post(`${contract}/units`), { label: 'Apt 4B' })).id
    }`;
    mariaMembership = (
      await created(http().post(`${unit}/members`), {
        fullName: 'María Gómez',
        phone: '04121234567',
        role: 'employee',
      })
    ).id;
    pedroMembership = (
      await created(http().post(`${unit}/members`), {
        fullName: 'Pedro Pérez',
        phone: '04129876543',
        role: 'secondary',
      })
    ).id;
    mariaToken = await appLogin('04121234567', 'maria-android-id');
  });

  afterEach(async () => {
    await ctx.app.close();
  });

  describe('uploading from the app', () => {
    it('stores each event once, however often or concurrently it is sent', async () => {
      const once = event();

      const [first, second] = await Promise.all([
        upload([once]).expect(200),
        upload([once]).expect(200),
      ]);
      const retry = await upload([once]).expect(200);

      expect(
        [first.body.results[0].status, second.body.results[0].status].sort(),
      ).toEqual(['duplicate', 'stored']);
      expect(retry.body.results).toEqual([
        { eventId: once.eventId, status: 'duplicate' },
      ]);
      const rows = await ctx.prisma.accessEvent.findMany();
      expect(rows).toHaveLength(1);
      expect(rows[0]).toMatchObject({
        channel: 'ble',
        direction: 'entry',
        deviceIdentifier: 'maria-android-id',
        reportedByApp: true,
        reportedByDevice: false,
      });
    });

    it('keeps the first result when the app sends the same event again', async () => {
      const first = event({ result: 'failed', reason: 'timeout' });
      await upload([first]).expect(200);

      await upload([{ ...first, result: 'granted', reason: undefined }]).expect(
        200,
      );

      expect(
        await ctx.prisma.accessEvent.findUniqueOrThrow({
          where: { id: first.eventId },
        }),
      ).toMatchObject({ result: 'failed', reason: 'timeout' });
    });

    it('never touches a remote opening with the same id, even of the same member and gate', async () => {
      const ble = event();
      const remote = await ctx.prisma.accessEvent.create({
        data: {
          id: ble.eventId,
          gateId,
          membershipId: mariaMembership,
          channel: 'remote',
          direction: 'entry',
          result: 'failed',
          reason: 'controller_timeout',
          occurredAt: new Date(ble.occurredAt),
          reportedByApp: true,
          userFullName: 'María Gómez',
          userFullNameNormalized: 'maria gomez',
          userPhone: '+584121234567',
          deviceIdentifier: 'maria-android-id',
          unitLabel: 'Apt 4B',
          contractName: 'Torres del Parque',
          gateName: 'Main gate (backend)',
        },
      });

      const attempt = await upload([ble]).expect(200);

      expect(attempt.body.results).toEqual([
        {
          eventId: ble.eventId,
          status: 'rejected',
          reason: 'event_id_conflict',
        },
      ]);
      expect(
        await ctx.prisma.accessEvent.findUniqueOrThrow({
          where: { id: ble.eventId },
        }),
      ).toEqual(remote);
    });

    it('keeps valid events and reports each rejection', async () => {
      const valid = event();
      const results = (
        await upload([
          valid,
          event({ membershipId: pedroMembership }),
          event({ result: 'denied' }),
          event({ result: 'denied', reason: 'outside_schedule' }),
          event({ occurredAt: '2025-01-01T00:00:00Z' }),
        ]).expect(200)
      ).body.results as { status: string; reason?: string }[];

      expect(results.map((r) => r.reason ?? r.status)).toEqual([
        'stored',
        'membership_not_found',
        'invalid_reason',
        'stored',
        'too_old',
      ]);
      expect(await ctx.prisma.accessEvent.count()).toBe(2);
    });

    it('never lets one user overwrite another user’s event', async () => {
      const shared = event();
      await upload([shared]).expect(200);
      const pedroToken = await appLogin('04129876543', 'pedro-android-id');

      const attempt = await upload(
        [
          {
            ...shared,
            membershipId: pedroMembership,
            snapshot: { ...shared.snapshot, userFullName: 'Forged' },
          },
        ],
        pedroToken,
        'pedro-android-id',
      ).expect(200);

      expect(attempt.body.results[0]).toMatchObject({
        status: 'rejected',
        reason: 'event_id_conflict',
      });
      expect(
        (
          await ctx.prisma.accessEvent.findUniqueOrThrow({
            where: { id: shared.eventId },
          })
        ).userFullName,
      ).toBe('María Gómez');
    });

    it('rejects uploads from another phone and invalid batches', async () => {
      const mismatch = await upload(
        [event()],
        mariaToken,
        'other-phone',
      ).expect(409);
      expect(mismatch.body.code).toBe('DEVICE_MISMATCH');
      await upload([]).expect(400);
      await upload(Array.from({ length: 101 }, () => event())).expect(400);
      await http()
        .post('/app/events/batch')
        .set('Authorization', `Bearer ${mariaToken}`)
        .send({ events: [event()] })
        .expect(400);
      // The app always says whether the person was entering or leaving.
      const { direction: _direction, ...withoutDirection } = event();
      await upload([withoutDirection]).expect(400);
      await upload([event({ direction: 'sideways' })]).expect(400);
    });
  });

  describe('reading the log', () => {
    it('pages the CMS log newest first, with filters', async () => {
      const base = Date.now() - 10 * 60_000;
      const at = (minute: number) =>
        new Date(base + minute * 60_000).toISOString();
      await upload([
        event({ occurredAt: at(1) }),
        event({
          occurredAt: at(2),
          result: 'denied',
          reason: 'gate_restricted',
        }),
        event({ occurredAt: at(3), direction: 'exit' }),
      ]).expect(200);

      const first = await cms(http().get(`${contract}/events?limit=2`)).expect(
        200,
      );
      const second = await cms(
        http().get(
          `${contract}/events?limit=2&cursor=${first.body.nextCursor}`,
        ),
      ).expect(200);
      const denied = await cms(
        http().get(`${contract}/events?result=denied`),
      ).expect(200);
      const exits = await cms(
        http().get(`${contract}/events?direction=exit`),
      ).expect(200);

      expect(
        first.body.items.map((e: { occurredAt: string }) => e.occurredAt),
      ).toEqual([at(3), at(2)]);
      expect(
        second.body.items.map((e: { occurredAt: string }) => e.occurredAt),
      ).toEqual([at(1)]);
      expect(second.body.nextCursor).toBeNull();
      expect(
        first.body.items.map((e: { direction: string }) => e.direction),
      ).toEqual(['exit', 'entry']);
      expect(
        exits.body.items.map((e: { occurredAt: string }) => e.occurredAt),
      ).toEqual([at(3)]);
      expect(denied.body.items).toHaveLength(1);
      expect(denied.body.items[0]).toMatchObject({
        reason: 'gate_restricted',
        snapshot: { userFullName: 'María Gómez', gateName: 'Main gate' },
      });

      const bad = await cms(
        http().get(`${contract}/events?cursor=garbage`),
      ).expect(400);
      expect(bad.body.code).toBe('INVALID_CURSOR');
    });

    it('finds a person by name or by phone, however the phone is written', async () => {
      await upload([event()]).expect(200);
      const pedroToken = await appLogin('04129876543', 'pedro-android-id');
      await upload(
        [
          event({
            membershipId: pedroMembership,
            snapshot: {
              ...event().snapshot,
              userFullName: 'Pedro Pérez',
              userPhone: '+584129876543',
            },
          }),
        ],
        pedroToken,
        'pedro-android-id',
      ).expect(200);
      const names = async (search: string) =>
        (
          await cms(http().get(`${contract}/events`).query({ search })).expect(
            200,
          )
        ).body.items.map(
          (e: { snapshot: { userFullName: string } }) =>
            e.snapshot.userFullName,
        );

      // Accents and case don't matter.
      expect(await names('gómez')).toEqual(['María Gómez']);
      expect(await names('MARIA')).toEqual(['María Gómez']);
      expect(await names('perez')).toEqual(['Pedro Pérez']);
      expect(await names('0412-987')).toEqual(['Pedro Pérez']);
      expect(await names('+58 412 1234567')).toEqual(['María Gómez']);
      expect(await names('nobody')).toEqual([]);
      await cms(http().get(`${contract}/events`).query({ search: 'x' })).expect(
        400,
      );
    });

    it('shows each app user only their own history', async () => {
      await upload([event(), event()]).expect(200);
      const pedroToken = await appLogin('04129876543', 'pedro-android-id');

      const maria = await http()
        .get('/app/events')
        .set('Authorization', `Bearer ${mariaToken}`)
        .expect(200);
      const pedro = await http()
        .get('/app/events')
        .set('Authorization', `Bearer ${pedroToken}`)
        .expect(200);

      expect(maria.body.items).toHaveLength(2);
      expect(pedro.body.items).toEqual([]);
    });

    it('shows a primary member the log of their own unit, and nobody else', async () => {
      await created(http().post(`${unit}/members`), {
        fullName: 'Ana Torres',
        phone: '04141112233',
        role: 'primary',
      });
      const anaToken = await appLogin('04141112233', 'ana-android-id');
      const otherUnit = `${contract}/units/${
        (await created(http().post(`${contract}/units`), { label: 'Apt 9C' }))
          .id
      }`;
      const juanMembership = (
        await created(http().post(`${otherUnit}/members`), {
          fullName: 'Juan Rivas',
          phone: '04165556677',
          role: 'primary',
        })
      ).id;
      const juanToken = await appLogin('04165556677', 'juan-android-id');
      await upload([event(), event({ direction: 'exit' })]).expect(200);
      await upload(
        [event({ membershipId: juanMembership })],
        juanToken,
        'juan-android-id',
      ).expect(200);
      const unitLog = (path: string, token: string) =>
        http()
          .get(`${path.replace('/cms/', '/app/')}/events`)
          .set('Authorization', `Bearer ${token}`);

      const all = await unitLog(unit, anaToken).expect(200);
      const exits = await unitLog(unit, anaToken)
        .query({ direction: 'exit' })
        .expect(200);

      expect(
        all.body.items.map((e: { membershipId: string }) => e.membershipId),
      ).toEqual([mariaMembership, mariaMembership]);
      expect(exits.body.items).toHaveLength(1);
      // Only active primaries of the unit: not its employees, not other units' primaries.
      const notPrimary = await unitLog(unit, mariaToken).expect(403);
      expect(notPrimary.body.code).toBe('NOT_PRIMARY_OF_UNIT');
      await unitLog(unit, juanToken).expect(403);
      await unitLog(otherUnit, anaToken).expect(403);
      // The unit must belong to the contract in the path…
      await unitLog(
        unit.replace(contract, `/cms/contracts/${randomUUID()}`),
        anaToken,
      ).expect(403);
      // …and stop being readable once the administration deletes it.
      await cms(http().delete(unit)).expect(204);
      await unitLog(unit, anaToken).expect(403);
    });
  });
});
