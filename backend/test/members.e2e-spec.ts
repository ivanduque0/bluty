import request from 'supertest';
import {
  createTestApp,
  loginAs,
  resetDatabase,
  seedCmsUser,
  type TestContext,
} from './utils/test-app.js';

describe('Members (e2e)', () => {
  let ctx: TestContext;
  let token: string;
  let contractId: string;
  let unitId: string;
  let base: string;

  const http = () => request(ctx.app.getHttpServer());
  const auth = (req: request.Test) =>
    req.set('Authorization', `Bearer ${token}`);

  const createUnit = async (limits: Record<string, number> = {}) => {
    const contract = await auth(http().post('/cms/contracts'))
      .send({
        name: 'Torres del Parque',
        timezone: 'America/Caracas',
        ...limits,
      })
      .expect(201);
    const unit = await auth(
      http().post(`/cms/contracts/${contract.body.id}/units`),
    )
      .send({ label: 'Apt 4B' })
      .expect(201);
    contractId = contract.body.id;
    unitId = unit.body.id;
    base = `/cms/contracts/${contractId}/units/${unitId}/members`;
  };

  beforeEach(async () => {
    ctx = await createTestApp();
    await resetDatabase(ctx.prisma);
    const staff = await seedCmsUser(ctx, 'staff');
    token = (await loginAs(ctx, staff)).accessToken;
    await createUnit();
  });

  afterEach(async () => {
    await ctx.app.close();
  });

  it('adds a member with access at any time, normalising the Venezuelan phone', async () => {
    const response = await auth(http().post(base))
      .send({
        fullName: 'María Gómez',
        phone: '0412-123-4567',
        role: 'employee',
      })
      .expect(201);

    expect(response.body).toMatchObject({
      unitId,
      role: 'employee',
      scheduleMode: 'always',
      schedule: [],
      suspended: false,
      user: { fullName: 'María Gómez', phone: '+584121234567', email: null },
    });
    expect(
      await ctx.prisma.auditLog.count({
        where: { action: 'membership.create' },
      }),
    ).toBe(1);
  });

  it('stores a schedule, splitting a window that crosses midnight', async () => {
    const response = await auth(http().post(base))
      .send({
        fullName: 'Night guard',
        phone: '04121111111',
        role: 'employee',
        schedule: [{ dayOfWeek: 'friday', start: '22:00', end: '06:00' }],
      })
      .expect(201);

    expect(response.body.scheduleMode).toBe('scheduled');
    expect(response.body.schedule).toEqual([
      { dayOfWeek: 'friday', start: '22:00', end: '24:00' },
      { dayOfWeek: 'saturday', start: '00:00', end: '06:00' },
    ]);
  });

  it('validates the body', async () => {
    const send = (body: object) => auth(http().post(base)).send(body);

    expect(
      (
        await send({ fullName: 'X Y', phone: '123', role: 'employee' }).expect(
          400,
        )
      ).body.code,
    ).toBe('INVALID_PHONE');
    expect(
      (
        await send({
          fullName: 'Owner',
          phone: '04122222222',
          role: 'primary',
          schedule: [{ dayOfWeek: 'monday', start: '08:00', end: '17:00' }],
        }).expect(400)
      ).body.code,
    ).toBe('INVALID_SCHEDULE');
    await send({ fullName: 'X Y', phone: '04123333333', role: 'admin' }).expect(
      400,
    );
    await send({
      fullName: 'X Y',
      phone: '04123333333',
      role: 'employee',
      schedule: [{ dayOfWeek: 'lunes', start: '8:00', end: '17:00' }],
    }).expect(400);
  });

  it('reuses the app user across units and rejects duplicates in the same unit', async () => {
    const first = await auth(http().post(base))
      .send({ fullName: 'Ana', phone: '04124444444', role: 'employee' })
      .expect(201);
    const otherUnit = await auth(
      http().post(`/cms/contracts/${contractId}/units`),
    )
      .send({ label: 'Apt 7A' })
      .expect(201);

    const second = await auth(
      http().post(
        `/cms/contracts/${contractId}/units/${otherUnit.body.id}/members`,
      ),
    )
      .send({
        fullName: 'Other name',
        phone: '+58 412 4444444',
        role: 'employee',
      })
      .expect(201);
    expect(second.body.user).toEqual(first.body.user);

    const duplicate = await auth(http().post(base))
      .send({ fullName: 'Ana', phone: '04124444444', role: 'secondary' })
      .expect(409);
    expect(duplicate.body.code).toBe('MEMBER_ALREADY_IN_UNIT');
  });

  it('enforces the member limit with a clear message', async () => {
    for (const phone of ['04125550001', '04125550002']) {
      await auth(http().post(base))
        .send({ fullName: 'Employee', phone, role: 'employee' })
        .expect(201);
    }

    const response = await auth(http().post(base))
      .send({ fullName: 'Employee', phone: '04125550003', role: 'employee' })
      .expect(409);

    expect(response.body).toMatchObject({
      code: 'MEMBER_LIMIT_EXCEEDED',
      message:
        'Unit Apt 4B already has 2 of 2 employees allowed by this contract',
    });
  });

  it('never exceeds the limit under concurrent requests (unit row lock)', async () => {
    await createUnit({ maxEmployeePerUnit: 1 });

    const responses = await Promise.all(
      [
        '04126660001',
        '04126660002',
        '04126660003',
        '04126660004',
        '04126660005',
      ].map((phone) =>
        auth(http().post(base)).send({
          fullName: 'Employee',
          phone,
          role: 'employee',
        }),
      ),
    );

    expect(responses.filter((r) => r.status === 201)).toHaveLength(1);
    expect(
      responses
        .filter((r) => r.status === 409)
        .every((r) => r.body.code === 'MEMBER_LIMIT_EXCEEDED'),
    ).toBe(true);
    expect(await ctx.prisma.membership.count({ where: { unitId } })).toBe(1);
  });

  it('updates the role and schedule, suspends, reactivates and removes', async () => {
    const member = (
      await auth(http().post(base))
        .send({ fullName: 'Luis', phone: '04127777777', role: 'employee' })
        .expect(201)
    ).body as { id: string };
    const url = `${base}/${member.id}`;

    const updated = await auth(http().patch(url))
      .send({
        role: 'secondary',
        schedule: [{ dayOfWeek: 'saturday', start: '09:00', end: '13:00' }],
      })
      .expect(200);
    expect(updated.body).toMatchObject({
      role: 'secondary',
      scheduleMode: 'scheduled',
      schedule: [{ dayOfWeek: 'saturday', start: '09:00', end: '13:00' }],
    });

    expect(
      (await auth(http().post(`${url}/suspend`)).expect(200)).body.suspended,
    ).toBe(true);
    expect(
      (await auth(http().post(`${url}/suspend`)).expect(409)).body.code,
    ).toBe('MEMBERSHIP_ALREADY_SUSPENDED');
    expect(
      (await auth(http().post(`${url}/reactivate`)).expect(200)).body.suspended,
    ).toBe(false);

    await auth(http().delete(url)).expect(204);
    const list = await auth(http().get(base)).expect(200);
    expect(list.body).toEqual([]);
    expect(
      await ctx.prisma.auditLog.findMany({
        where: { entityType: 'membership' },
        orderBy: { createdAt: 'asc' },
        select: { action: true },
      }),
    ).toEqual([
      { action: 'membership.create' },
      { action: 'membership.update' },
      { action: 'membership.suspend' },
      { action: 'membership.reactivate' },
      { action: 'membership.delete' },
    ]);
  });

  it('returns 404 for unknown units and members', async () => {
    await auth(
      http().get(
        `/cms/contracts/${contractId}/units/3f1c2a9e-8b7d-4c6a-9e1f-2b3c4d5e6f70/members`,
      ),
    ).expect(404);
    await auth(
      http().delete(`${base}/3f1c2a9e-8b7d-4c6a-9e1f-2b3c4d5e6f70`),
    ).expect(404);
  });
});
