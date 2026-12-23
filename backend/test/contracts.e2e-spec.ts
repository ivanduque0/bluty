import request from 'supertest';
import {
  createTestApp,
  loginAs,
  resetDatabase,
  seedCmsUser,
  type TestContext,
} from './utils/test-app.js';

describe('Contracts, units and gates (e2e)', () => {
  let ctx: TestContext;
  let token: string;

  const http = () => request(ctx.app.getHttpServer());
  const auth = (req: request.Test) =>
    req.set('Authorization', `Bearer ${token}`);

  const createContract = async (body: Record<string, unknown> = {}) =>
    (
      await auth(http().post('/cms/contracts'))
        .send({
          name: 'Torres del Parque',
          timezone: 'America/Bogota',
          ...body,
        })
        .expect(201)
    ).body as { id: string };

  beforeEach(async () => {
    ctx = await createTestApp();
    await resetDatabase(ctx.prisma);
    // Staff can manage contracts, not only super admins.
    const staff = await seedCmsUser(ctx, 'staff');
    token = (await loginAs(ctx, staff)).accessToken;
  });

  afterEach(async () => {
    await ctx.app.close();
  });

  it('requires a CMS access token', async () => {
    await http().get('/cms/contracts').expect(401);
  });

  describe('contracts', () => {
    it('creates a contract with default member limits and audits it', async () => {
      const response = await auth(http().post('/cms/contracts'))
        .send({ name: '  Torres del Parque ', timezone: 'America/Bogota' })
        .expect(201);

      expect(response.body).toMatchObject({
        name: 'Torres del Parque',
        address: null,
        timezone: 'America/Bogota',
        maxPrimaryPerUnit: 2,
        maxSecondaryPerUnit: 2,
        maxEmployeePerUnit: 2,
      });
      expect(
        await ctx.prisma.auditLog.count({
          where: { action: 'contract.create', entityId: response.body.id },
        }),
      ).toBe(1);
    });

    it('rejects an unknown time zone and out-of-range limits', async () => {
      const zone = await auth(http().post('/cms/contracts'))
        .send({ name: 'Torres', timezone: 'Mars/Olympus' })
        .expect(400);
      expect(zone.body.code).toBe('INVALID_TIME_ZONE');

      const limit = await auth(http().post('/cms/contracts'))
        .send({ name: 'Torres', timezone: 'UTC', maxPrimaryPerUnit: -1 })
        .expect(400);
      expect(limit.body.message).toEqual([
        expect.stringContaining('maxPrimaryPerUnit'),
      ]);
      expect(await ctx.prisma.contract.count()).toBe(0);
    });

    it('updates details and limits, and lists and gets active contracts', async () => {
      const { id } = await createContract();

      await auth(http().patch(`/cms/contracts/${id}`))
        .send({ maxSecondaryPerUnit: 4, address: 'Calle 1' })
        .expect(200);

      const list = await auth(http().get('/cms/contracts')).expect(200);
      expect(list.body).toEqual([
        expect.objectContaining({
          id,
          address: 'Calle 1',
          maxSecondaryPerUnit: 4,
        }),
      ]);
      await auth(http().get(`/cms/contracts/${id}`)).expect(200);
    });

    it('soft-deletes a contract, making it and its units and gates inaccessible', async () => {
      const { id } = await createContract();
      await auth(http().post(`/cms/contracts/${id}/units`))
        .send({ label: 'Apt 1' })
        .expect(201);

      await auth(http().delete(`/cms/contracts/${id}`)).expect(204);

      await auth(http().get(`/cms/contracts/${id}`)).expect(404);
      await auth(http().get(`/cms/contracts/${id}/units`)).expect(404);
      await auth(http().get(`/cms/contracts/${id}/gates`)).expect(404);
      expect(
        await auth(http().get('/cms/contracts')).expect(200),
      ).toHaveProperty('body', []);
      const row = await ctx.prisma.contract.findUnique({ where: { id } });
      expect(row?.deletedAt).toBeInstanceOf(Date);
    });

    it('returns 404 for unknown contracts and 400 for invalid ids', async () => {
      await auth(
        http().get('/cms/contracts/3f1c2a9e-8b7d-4c6a-9e1f-2b3c4d5e6f70'),
      ).expect(404);
      await auth(http().get('/cms/contracts/not-a-uuid')).expect(400);
    });
  });

  describe('units', () => {
    it('creates, renames, lists and deletes units', async () => {
      const { id } = await createContract();
      const unit = (
        await auth(http().post(`/cms/contracts/${id}/units`))
          .send({ label: 'Apt 4B' })
          .expect(201)
      ).body as { id: string };

      await auth(http().patch(`/cms/contracts/${id}/units/${unit.id}`))
        .send({ label: 'Apt 4C' })
        .expect(200);
      const list = await auth(http().get(`/cms/contracts/${id}/units`)).expect(
        200,
      );
      expect(list.body).toEqual([expect.objectContaining({ label: 'Apt 4C' })]);

      await auth(http().delete(`/cms/contracts/${id}/units/${unit.id}`)).expect(
        204,
      );
      expect(
        (await auth(http().get(`/cms/contracts/${id}/units`)).expect(200)).body,
      ).toEqual([]);
    });

    it('enforces unique labels among active units only (partial unique index)', async () => {
      const { id } = await createContract();
      const first = (
        await auth(http().post(`/cms/contracts/${id}/units`))
          .send({ label: 'Apt 1' })
          .expect(201)
      ).body as { id: string };

      const taken = await auth(http().post(`/cms/contracts/${id}/units`))
        .send({ label: 'Apt 1' })
        .expect(409);
      expect(taken.body.code).toBe('UNIT_LABEL_TAKEN');

      await auth(
        http().delete(`/cms/contracts/${id}/units/${first.id}`),
      ).expect(204);
      await auth(http().post(`/cms/contracts/${id}/units`))
        .send({ label: 'Apt 1' })
        .expect(201);
    });

    it('does not reach a unit through another contract', async () => {
      const a = await createContract();
      const b = await createContract({ name: 'Other' });
      const unit = (
        await auth(http().post(`/cms/contracts/${a.id}/units`))
          .send({ label: 'Apt 1' })
          .expect(201)
      ).body as { id: string };

      await auth(
        http().delete(`/cms/contracts/${b.id}/units/${unit.id}`),
      ).expect(404);
    });
  });

  describe('gates', () => {
    it('creates, renames and deletes gates, with unique names among active gates', async () => {
      const { id } = await createContract();
      const gate = (
        await auth(http().post(`/cms/contracts/${id}/gates`))
          .send({ name: 'Main gate' })
          .expect(201)
      ).body as { id: string };

      const taken = await auth(http().post(`/cms/contracts/${id}/gates`))
        .send({ name: 'Main gate' })
        .expect(409);
      expect(taken.body.code).toBe('GATE_NAME_TAKEN');

      await auth(http().patch(`/cms/contracts/${id}/gates/${gate.id}`))
        .send({ name: 'Vehicle gate' })
        .expect(200);
      await auth(http().delete(`/cms/contracts/${id}/gates/${gate.id}`)).expect(
        204,
      );
      await auth(http().post(`/cms/contracts/${id}/gates`))
        .send({ name: 'Vehicle gate' })
        .expect(201);

      expect(
        await ctx.prisma.auditLog.findMany({
          where: { entityType: 'gate' },
          orderBy: { createdAt: 'asc' },
          select: { action: true },
        }),
      ).toEqual([
        { action: 'gate.create' },
        { action: 'gate.update' },
        { action: 'gate.delete' },
        { action: 'gate.create' },
      ]);
    });

    it('stores the type of a gate: vehicle by default, kept by a rename', async () => {
      const { id } = await createContract();
      const gates = `/cms/contracts/${id}/gates`;
      const gate = (
        await auth(http().post(gates)).send({ name: 'Door' }).expect(201)
      ).body as { id: string; type: string };
      expect(gate.type).toBe('vehicle');

      await auth(http().patch(`${gates}/${gate.id}`))
        .send({ name: 'Door', type: 'pedestrian' })
        .expect(200);
      await auth(http().patch(`${gates}/${gate.id}`))
        .send({ name: 'Side door' })
        .expect(200);
      const listed = await auth(http().get(gates)).expect(200);
      expect(listed.body).toEqual([
        expect.objectContaining({ name: 'Side door', type: 'pedestrian' }),
      ]);

      await auth(http().post(gates))
        .send({ name: 'Other', type: 'elevator' })
        .expect(400);
      await auth(http().patch(`${gates}/${gate.id}`))
        .send({ name: 'Side door', type: null })
        .expect(400);
    });

    it('refuses to delete a gate while an actuator is installed on it', async () => {
      const { id } = await createContract();
      const gate = (
        await auth(http().post(`/cms/contracts/${id}/gates`))
          .send({ name: 'Main gate' })
          .expect(201)
      ).body as { id: string };
      const actuator = await ctx.prisma.actuator.create({
        data: { contractId: id, gateId: gate.id, ipAddress: '192.168.1.50' },
      });

      const blocked = await auth(
        http().delete(`/cms/contracts/${id}/gates/${gate.id}`),
      ).expect(409);
      expect(blocked.body.code).toBe('GATE_HAS_ACTUATOR');

      await ctx.prisma.actuator.delete({ where: { id: actuator.id } });
      await auth(http().delete(`/cms/contracts/${id}/gates/${gate.id}`)).expect(
        204,
      );
    });
  });
});
