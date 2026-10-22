import request from 'supertest';
import {
  createTestApp,
  loginAs,
  resetDatabase,
  seedCmsUser,
  type TestContext,
} from './utils/test-app.js';

describe('Devices (e2e)', () => {
  let ctx: TestContext;
  let token: string;
  let adminPassword: string;
  let contract: string;
  let mainGate: string;
  let sideDoor: string;

  const http = () => request(ctx.app.getHttpServer());
  const auth = (req: request.Test) =>
    req.set('Authorization', `Bearer ${token}`);
  const created = async (req: request.Test, body: object) =>
    ((await auth(req).send(body).expect(201)).body as { id: string }).id;

  const lobby = {
    name: 'Lobby',
    ipAddress: '192.168.1.10',
    connectivity: 'online',
  };

  beforeEach(async () => {
    ctx = await createTestApp();
    await resetDatabase(ctx.prisma);
    // Devices are managed by super admins only.
    const admin = await seedCmsUser(ctx, 'super_admin');
    adminPassword = admin.password;
    token = (await loginAs(ctx, admin)).accessToken;

    contract = `/cms/contracts/${await created(http().post('/cms/contracts'), {
      name: 'Torres del Parque',
      timezone: 'America/Caracas',
    })}`;
    mainGate = await created(http().post(`${contract}/gates`), {
      name: 'Main gate',
    });
    sideDoor = await created(http().post(`${contract}/gates`), {
      name: 'Side door',
    });
  });

  afterEach(async () => {
    await ctx.app.close();
  });

  describe('permissions', () => {
    it('forbids staff from every device route, reads included', async () => {
      const staff = await seedCmsUser(ctx, 'staff', 'ops@bluty.test');
      const staffToken = (await loginAs(ctx, staff)).accessToken;
      const asStaff = (req: request.Test) =>
        req.set('Authorization', `Bearer ${staffToken}`);
      const controller = await created(
        http().post(`${contract}/controllers`),
        lobby,
      );
      const actuator = await created(http().post(`${contract}/actuators`), {
        gateId: mainGate,
        ipAddress: '192.168.1.20',
      });

      // Built one at a time: supertest starts the server for each request and closes
      // it when that request ends, so requests made up front lose it.
      const forbidden = [
        () => http().get(`${contract}/controllers`),
        () => http().post(`${contract}/controllers`).send(lobby),
        () =>
          http()
            .patch(`${contract}/controllers/${controller}`)
            .send({ name: 'Hall' }),
        () =>
          http().post(`${contract}/controllers/${controller}/rotate-secret`),
        () =>
          http()
            .post(`${contract}/controllers/${controller}/provisioning`)
            .send({ currentPassword: 'a-long-test-password' }),
        () => http().delete(`${contract}/controllers/${controller}`),
        () => http().get(`${contract}/controllers/${controller}/actuators`),
        () =>
          http().post(
            `${contract}/controllers/${controller}/actuators/${actuator}`,
          ),
        () => http().get(`${contract}/actuators`),
        () =>
          http()
            .post(`${contract}/actuators`)
            .send({ gateId: sideDoor, ipAddress: '192.168.1.21' }),
        () =>
          http()
            .patch(`${contract}/actuators/${actuator}`)
            .send({ ipAddress: '192.168.1.22' }),
        () => http().delete(`${contract}/actuators/${actuator}`),
      ];
      for (const req of forbidden) await asStaff(req()).expect(403);

      // Nothing changed.
      const controllers = await auth(
        http().get(`${contract}/controllers`),
      ).expect(200);
      expect(controllers.body).toMatchObject([{ name: 'Lobby' }]);
      const actuators = await auth(http().get(`${contract}/actuators`)).expect(
        200,
      );
      expect(actuators.body).toHaveLength(1);
    });
  });

  describe('controllers', () => {
    it('returns the secret only on creation, stores it encrypted and never lists it', async () => {
      const response = await auth(http().post(`${contract}/controllers`))
        .send({ ...lobby, description: 'Behind the desk' })
        .expect(201);

      expect(response.headers['cache-control']).toBe('no-store');
      expect(response.body).toMatchObject({
        name: 'Lobby',
        description: 'Behind the desk',
        ipAddress: '192.168.1.10',
        connectivity: 'online',
        bleName: expect.stringMatching(/^BLUTY-[0-9A-F]{12}$/),
        thingName: `bluty-${response.body.id}`,
        status: 'offline',
        secret: expect.stringMatching(/^[A-Za-z0-9_-]{43}$/),
      });

      const row = await ctx.prisma.controller.findUniqueOrThrow({
        where: { id: response.body.id },
      });
      expect(row.secretEncrypted).toMatch(/^v1\./);
      expect(row.secretEncrypted).not.toContain(response.body.secret);

      const list = await auth(http().get(`${contract}/controllers`)).expect(
        200,
      );
      expect(list.body).toHaveLength(1);
      expect(list.body[0]).not.toHaveProperty('secret');
      expect(
        JSON.stringify(await ctx.prisma.auditLog.findMany()),
      ).not.toContain(response.body.secret);
    });

    it('updates, rotates the secret and deletes', async () => {
      const id = await created(http().post(`${contract}/controllers`), lobby);

      const updated = await auth(http().patch(`${contract}/controllers/${id}`))
        .send({ connectivity: 'ble_only', description: 'Garage wall' })
        .expect(200);
      expect(updated.body).toMatchObject({
        connectivity: 'ble_only',
        thingName: null,
        description: 'Garage wall',
      });

      const before = await ctx.prisma.controller.findUniqueOrThrow({
        where: { id },
      });
      const rotated = await auth(
        http().post(`${contract}/controllers/${id}/rotate-secret`),
      ).expect(200);
      const after = await ctx.prisma.controller.findUniqueOrThrow({
        where: { id },
      });
      expect(rotated.body.secret).toMatch(/^[A-Za-z0-9_-]{43}$/);
      expect(after.secretEncrypted).not.toBe(before.secretEncrypted);

      await auth(http().delete(`${contract}/controllers/${id}`)).expect(204);
      await auth(http().delete(`${contract}/controllers/${id}`)).expect(404);

      expect(
        (
          await ctx.prisma.auditLog.findMany({
            where: { entityType: 'controller' },
            orderBy: { createdAt: 'asc' },
          })
        ).map((e) => e.action),
      ).toEqual([
        'controller.create',
        'controller.update',
        'controller.rotate_secret',
        'controller.delete',
      ]);
    });

    describe('provisioning data', () => {
      const provisioning = (id: string, body: object) =>
        auth(http().post(`${contract}/controllers/${id}/provisioning`)).send(
          body,
        );

      it('with the password: the current secret, not rotated, and the gates of its linked actuators; audited without the secret', async () => {
        const createdController = await auth(
          http().post(`${contract}/controllers`),
        )
          .send(lobby)
          .expect(201);
        const id = createdController.body.id as string;
        for (const [gateId, ipAddress] of [
          [sideDoor, '192.168.1.21'],
          [mainGate, '192.168.1.20'],
        ]) {
          const actuator = await created(http().post(`${contract}/actuators`), {
            gateId,
            ipAddress,
          });
          await auth(
            http().post(`${contract}/controllers/${id}/actuators/${actuator}`),
          ).expect(201);
        }
        const before = await ctx.prisma.controller.findUniqueOrThrow({
          where: { id },
        });

        const response = await provisioning(id, {
          currentPassword: adminPassword,
        }).expect(200);

        expect(response.headers['cache-control']).toBe('no-store');
        expect(response.body).toEqual({
          controllerId: id,
          secret: createdController.body.secret,
          gateIds: [mainGate, sideDoor].sort(),
        });
        const after = await ctx.prisma.controller.findUniqueOrThrow({
          where: { id },
        });
        expect(after.secretEncrypted).toBe(before.secretEncrypted);
        const entries = await ctx.prisma.auditLog.findMany({
          where: { action: 'controller.view_provisioning' },
        });
        expect(entries).toMatchObject([
          { entityType: 'controller', entityId: id },
        ]);
        expect(
          JSON.stringify(await ctx.prisma.auditLog.findMany()),
        ).not.toContain(createdController.body.secret);
      });

      it('a wrong or missing password: 400 and nothing audited', async () => {
        const id = await created(http().post(`${contract}/controllers`), lobby);

        const wrong = await provisioning(id, {
          currentPassword: 'not-my-password',
        }).expect(400);
        expect(wrong.body.code).toBe('WRONG_CURRENT_PASSWORD');
        expect(wrong.body).not.toHaveProperty('secret');
        await provisioning(id, {}).expect(400);
        await provisioning(id, { currentPassword: '' }).expect(400);

        expect(
          await ctx.prisma.auditLog.count({
            where: { action: 'controller.view_provisioning' },
          }),
        ).toBe(0);
      });

      it('an unknown controller: 404 with the right password', async () => {
        await provisioning('00000000-0000-4000-8000-000000000000', {
          currentPassword: adminPassword,
        }).expect(404);
      });

      it('limits password guesses per user', async () => {
        const id = await created(http().post(`${contract}/controllers`), lobby);
        const wrong = () =>
          provisioning(id, { currentPassword: 'not-my-password' });

        for (let i = 0; i < 5; i++) await wrong().expect(400);
        await wrong().expect(429);
        await provisioning(id, { currentPassword: adminPassword }).expect(429);
      });
    });

    it('validates the body', async () => {
      const send = (body: object) =>
        auth(http().post(`${contract}/controllers`))
          .send(body)
          .expect(400);

      await send({ ...lobby, ipAddress: '300.1.1.1' });
      await send({ ...lobby, ipAddress: '192.168.1.0/24' });
      await send({ ...lobby, connectivity: 'wifi' });
      await send({ ...lobby, name: 'X' });
      const id = await created(http().post(`${contract}/controllers`), lobby);
      await auth(http().patch(`${contract}/controllers/${id}`))
        .send({ name: null })
        .expect(400);
    });
  });

  describe('actuators and IP addresses', () => {
    it('keeps IPs unique across controllers and actuators of a contract', async () => {
      const controllerId = await created(
        http().post(`${contract}/controllers`),
        lobby,
      );

      const taken = await auth(http().post(`${contract}/actuators`))
        .send({ gateId: mainGate, ipAddress: '192.168.1.10' })
        .expect(409);
      expect(taken.body.code).toBe('IP_ADDRESS_TAKEN');

      const actuator = await created(http().post(`${contract}/actuators`), {
        gateId: mainGate,
        ipAddress: '192.168.1.20',
      });
      const moved = await auth(
        http().patch(`${contract}/controllers/${controllerId}`),
      )
        .send({ ipAddress: '192.168.1.20' })
        .expect(409);
      expect(moved.body.code).toBe('IP_ADDRESS_TAKEN');

      await auth(http().patch(`${contract}/actuators/${actuator}`))
        .send({ ipAddress: '192.168.1.21' })
        .expect(200);
    });

    it('serialises concurrent requests: the same IP is given out only once', async () => {
      const responses = await Promise.all([
        auth(http().post(`${contract}/controllers`)).send({
          ...lobby,
          ipAddress: '192.168.1.50',
        }),
        auth(http().post(`${contract}/actuators`)).send({
          gateId: mainGate,
          ipAddress: '192.168.1.50',
        }),
        auth(http().post(`${contract}/actuators`)).send({
          gateId: sideDoor,
          ipAddress: '192.168.1.50',
        }),
      ]);

      expect(responses.map((r) => r.status).sort()).toEqual([201, 409, 409]);
    });

    it('allows one actuator per gate, and blocks deleting its gate until it is removed', async () => {
      const actuator = await created(http().post(`${contract}/actuators`), {
        gateId: mainGate,
        ipAddress: '192.168.1.20',
      });

      const second = await auth(http().post(`${contract}/actuators`))
        .send({ gateId: mainGate, ipAddress: '192.168.1.21' })
        .expect(409);
      expect(second.body.code).toBe('GATE_ALREADY_HAS_ACTUATOR');

      const blocked = await auth(
        http().delete(`${contract}/gates/${mainGate}`),
      ).expect(409);
      expect(blocked.body.code).toBe('GATE_HAS_ACTUATOR');

      await auth(http().delete(`${contract}/actuators/${actuator}`)).expect(
        204,
      );
      await auth(http().delete(`${contract}/gates/${mainGate}`)).expect(204);

      const gone = await auth(http().post(`${contract}/actuators`))
        .send({ gateId: mainGate, ipAddress: '192.168.1.22' })
        .expect(404);
      expect(gone.body.code).toBe('GATE_NOT_FOUND');
    });
  });

  describe('links', () => {
    it('links with a one-time key, rotates it, and goes away with either device', async () => {
      const controller = await created(
        http().post(`${contract}/controllers`),
        lobby,
      );
      const actuator = await created(http().post(`${contract}/actuators`), {
        gateId: mainGate,
        ipAddress: '192.168.1.20',
      });
      const path = `${contract}/controllers/${controller}/actuators/${actuator}`;

      const linked = await auth(http().post(path)).expect(201);
      expect(linked.headers['cache-control']).toBe('no-store');
      expect(linked.body).toMatchObject({
        actuatorId: actuator,
        localKey: expect.stringMatching(/^[A-Za-z0-9_-]{43}$/),
      });
      const twice = await auth(http().post(path)).expect(409);
      expect(twice.body.code).toBe('DEVICE_LINK_EXISTS');

      const rotated = await auth(http().post(`${path}/rotate-key`)).expect(200);
      expect(rotated.body.localKey).not.toBe(linked.body.localKey);

      const list = await auth(
        http().get(`${contract}/controllers/${controller}/actuators`),
      ).expect(200);
      expect(list.body).toEqual([
        { actuatorId: actuator, createdAt: expect.any(String) },
      ]);

      await auth(http().delete(`${contract}/actuators/${actuator}`)).expect(
        204,
      );
      expect(await ctx.prisma.controllerActuator.count()).toBe(0);
      await auth(http().delete(path)).expect(404);
    });

    it('does not link devices of different contracts', async () => {
      const other = `/cms/contracts/${await created(
        http().post('/cms/contracts'),
        { name: 'Other building', timezone: 'America/Caracas' },
      )}`;
      const otherGate = await created(http().post(`${other}/gates`), {
        name: 'Main gate',
      });
      const foreign = await created(http().post(`${other}/actuators`), {
        gateId: otherGate,
        ipAddress: '192.168.1.20',
      });
      const controller = await created(
        http().post(`${contract}/controllers`),
        lobby,
      );

      const response = await auth(
        http().post(
          `${contract}/controllers/${controller}/actuators/${foreign}`,
        ),
      ).expect(404);
      expect(response.body.code).toBe('ACTUATOR_NOT_FOUND');
    });
  });

  it('requires a CMS access token', async () => {
    await http().get(`${contract}/controllers`).expect(401);
    await http().post(`${contract}/actuators`).expect(401);
  });
});
