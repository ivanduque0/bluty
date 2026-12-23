import request from 'supertest';
import {
  createTestApp,
  loginAs,
  resetDatabase,
  seedCmsUser,
  type TestContext,
} from './utils/test-app.js';

describe('Restrictions (e2e)', () => {
  let ctx: TestContext;
  let token: string;
  let contract: string;
  let unit: string;
  let member: string;
  let mainGate: string;
  let sideGate: string;

  const http = () => request(ctx.app.getHttpServer());
  const auth = (req: request.Test) =>
    req.set('Authorization', `Bearer ${token}`);
  const created = async (req: request.Test, body: object) =>
    ((await auth(req).send(body).expect(201)).body as { id: string }).id;

  beforeEach(async () => {
    ctx = await createTestApp();
    await resetDatabase(ctx.prisma);
    const staff = await seedCmsUser(ctx, 'staff');
    token = (await loginAs(ctx, staff)).accessToken;

    const c = await created(http().post('/cms/contracts'), {
      name: 'Torres del Parque',
      timezone: 'America/Caracas',
    });
    contract = `/cms/contracts/${c}`;
    mainGate = await created(http().post(`${contract}/gates`), {
      name: 'Main gate',
    });
    sideGate = await created(http().post(`${contract}/gates`), {
      name: 'Side door',
    });
    unit = `${contract}/units/${await created(http().post(`${contract}/units`), { label: 'Apt 4B' })}`;
    member = `${unit}/members/${await created(http().post(`${unit}/members`), {
      fullName: 'María Gómez',
      phone: '04121234567',
      role: 'employee',
    })}`;
  });

  afterEach(async () => {
    await ctx.app.close();
  });

  it('restricts at each level and lists them per level', async () => {
    await auth(
      http().put(`${contract}/restrictions/services/remote_open`),
    ).expect(204);
    await auth(http().put(`${unit}/restrictions/gates/${mainGate}`)).expect(
      204,
    );
    await auth(http().put(`${member}/restrictions/services/ble_open`)).expect(
      204,
    );

    const contractLevel = await auth(
      http().get(`${contract}/restrictions`),
    ).expect(200);
    const unitLevel = await auth(http().get(`${unit}/restrictions`)).expect(
      200,
    );
    const memberLevel = await auth(http().get(`${member}/restrictions`)).expect(
      200,
    );

    expect(contractLevel.body).toMatchObject({
      gates: [],
      services: [{ service: 'remote_open', createdByType: 'cms_user' }],
    });
    expect(unitLevel.body).toMatchObject({
      gates: [{ gateId: mainGate, gateName: 'Main gate' }],
      services: [],
    });
    expect(memberLevel.body).toMatchObject({
      gates: [],
      services: [{ service: 'ble_open' }],
    });
  });

  it('restricting twice is a no-op: same response, one restriction, one audit entry', async () => {
    const path = `${unit}/restrictions/gates/${mainGate}`;
    await auth(http().put(path)).expect(204);
    await auth(http().put(path)).expect(204); // repeated on purpose

    const list = await auth(http().get(`${unit}/restrictions`)).expect(200);
    expect(list.body.gates).toHaveLength(1);
    expect(
      await ctx.prisma.auditLog.count({
        where: { action: 'gate_restriction.create' },
      }),
    ).toBe(1);
  });

  it('reports effective access with the widest level that blocks each item', async () => {
    await auth(http().put(`${member}/restrictions/gates/${mainGate}`)).expect(
      204,
    );
    await auth(http().put(`${contract}/restrictions/gates/${mainGate}`)).expect(
      204,
    );
    await auth(http().put(`${unit}/restrictions/services/remote_open`)).expect(
      204,
    );

    const response = await auth(http().get(`${member}/access`)).expect(200);

    expect(response.body).toEqual({
      gates: [
        {
          gateId: mainGate,
          name: 'Main gate',
          type: 'vehicle',
          allowed: false,
          restrictedAt: 'contract',
        },
        {
          gateId: sideGate,
          name: 'Side door',
          type: 'vehicle',
          allowed: true,
          restrictedAt: null,
        },
      ],
      services: [
        { service: 'remote_open', allowed: false, restrictedAt: 'unit' },
        { service: 'ble_open', allowed: true, restrictedAt: null },
      ],
    });
  });

  it('lifts a restriction only at the level where it was set', async () => {
    await auth(http().put(`${contract}/restrictions/gates/${sideGate}`)).expect(
      204,
    );

    const missing = await auth(
      http().delete(`${member}/restrictions/gates/${sideGate}`),
    ).expect(404);
    expect(missing.body.code).toBe('RESTRICTION_NOT_FOUND');

    await auth(
      http().delete(`${contract}/restrictions/gates/${sideGate}`),
    ).expect(204);
    const access = await auth(http().get(`${member}/access`)).expect(200);
    expect(
      (access.body.gates as { allowed: boolean }[]).every((g) => g.allowed),
    ).toBe(true);
    expect(
      await ctx.prisma.auditLog.count({
        where: { action: 'gate_restriction.delete' },
      }),
    ).toBe(1);
  });

  it('rejects unknown services, foreign gates and missing paths', async () => {
    await auth(http().put(`${contract}/restrictions/services/teleport`)).expect(
      400,
    );

    const other = await created(http().post('/cms/contracts'), {
      name: 'Other building',
      timezone: 'America/Caracas',
    });
    const foreignGate = await created(
      http().post(`/cms/contracts/${other}/gates`),
      { name: 'Foreign gate' },
    );
    const foreign = await auth(
      http().put(`${unit}/restrictions/gates/${foreignGate}`),
    ).expect(404);
    expect(foreign.body.code).toBe('GATE_NOT_FOUND');

    await auth(http().delete(member)).expect(204);
    const gone = await auth(http().get(`${member}/access`)).expect(404);
    expect(gone.body.code).toBe('MEMBERSHIP_NOT_FOUND');
  });

  it('requires a CMS access token', async () => {
    await http().get(`${contract}/restrictions`).expect(401);
    await http().put(`${unit}/restrictions/gates/${mainGate}`).expect(401);
  });
});
