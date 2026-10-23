import request from 'supertest';
import {
  createTestApp,
  loginAs,
  resetDatabase,
  seedCmsUser,
  type TestContext,
} from './utils/test-app.js';

describe('Device networks (e2e)', () => {
  let ctx: TestContext;
  let token: string;
  let adminPassword: string;
  let contract: string;
  let networks: string;

  const http = () => request(ctx.app.getHttpServer());
  const auth = (req: request.Test) =>
    req.set('Authorization', `Bearer ${token}`);
  const created = async (req: request.Test, body: object) =>
    ((await auth(req).send(body).expect(201)).body as { id: string }).id;

  const building = {
    name: 'Building',
    ssid: 'bluty-building',
    password: 'wifi-pass-123',
    netmask: '255.255.255.0',
    gateway: '192.168.1.1',
  };

  beforeEach(async () => {
    ctx = await createTestApp();
    await resetDatabase(ctx.prisma);
    const admin = await seedCmsUser(ctx, 'super_admin');
    adminPassword = admin.password;
    token = (await loginAs(ctx, admin)).accessToken;

    contract = `/cms/contracts/${await created(http().post('/cms/contracts'), {
      name: 'Torres del Parque',
      timezone: 'America/Caracas',
    })}`;
    networks = `${contract}/device-networks`;
  });

  afterEach(async () => {
    await ctx.app.close();
  });

  it('forbids staff from every network route, reads included', async () => {
    const staff = await seedCmsUser(ctx, 'staff', 'ops@bluty.test');
    const staffToken = (await loginAs(ctx, staff)).accessToken;
    const asStaff = (req: request.Test) =>
      req.set('Authorization', `Bearer ${staffToken}`);
    const network = await created(http().post(networks), building);

    const forbidden = [
      () => http().get(networks),
      () =>
        http()
          .post(networks)
          .send({ ...building, name: 'Entrance' }),
      () => http().patch(`${networks}/${network}`).send({ name: 'Tower' }),
      () => http().delete(`${networks}/${network}`),
      () =>
        http()
          .post(`${networks}/${network}/password`)
          .send({ currentPassword: 'a-long-test-password' }),
    ];
    for (const req of forbidden) await asStaff(req()).expect(403);

    const list = await auth(http().get(networks)).expect(200);
    expect(list.body).toMatchObject([{ name: 'Building' }]);
    expect(
      await ctx.prisma.auditLog.count({
        where: { action: 'device_network.view_password' },
      }),
    ).toBe(0);
  });

  it('creates, lists, updates and deletes; the password is stored encrypted and never returned or audited', async () => {
    const response = await auth(http().post(networks))
      .send(building)
      .expect(201);
    expect(response.body).toEqual({
      id: expect.any(String),
      contractId: expect.any(String),
      name: 'Building',
      ssid: 'bluty-building',
      netmask: '255.255.255.0',
      gateway: '192.168.1.1',
      createdAt: expect.any(String),
      updatedAt: expect.any(String),
    });
    const id = response.body.id as string;
    const row = await ctx.prisma.deviceNetwork.findUniqueOrThrow({
      where: { id },
    });
    expect(row.passwordEncrypted).not.toContain('wifi-pass-123');

    await created(http().post(networks), {
      ...building,
      name: 'Annex',
      gateway: '10.0.0.1',
    });
    const list = await auth(http().get(networks)).expect(200);
    expect(list.body.map((n: { name: string }) => n.name)).toEqual([
      'Annex',
      'Building',
    ]);
    expect(JSON.stringify(list.body)).not.toContain('wifi-pass-123');

    const updated = await auth(http().patch(`${networks}/${id}`))
      .send({ name: 'Tower A', password: 'new-wifi-pass' })
      .expect(200);
    expect(updated.body).toMatchObject({ name: 'Tower A' });
    expect(updated.body).not.toHaveProperty('password');

    await auth(http().delete(`${networks}/${id}`)).expect(204);
    await auth(http().delete(`${networks}/${id}`)).expect(404);

    const entries = await ctx.prisma.auditLog.findMany({
      where: { entityType: 'device_network', entityId: id },
      orderBy: { createdAt: 'asc' },
    });
    expect(entries.map((e) => e.action)).toEqual([
      'device_network.create',
      'device_network.update',
      'device_network.delete',
    ]);
    expect(entries[1]?.after).toMatchObject({ passwordChanged: true });
    const audited = JSON.stringify(await ctx.prisma.auditLog.findMany());
    expect(audited).not.toContain('wifi-pass-123');
    expect(audited).not.toContain('new-wifi-pass');
  });

  it('validates the body and the network it describes', async () => {
    const send = (body: object) =>
      auth(http().post(networks)).send({ ...building, ...body });

    await send({ name: 'X' }).expect(400);
    await send({ ssid: '' }).expect(400);
    await send({ ssid: 'x'.repeat(33) }).expect(400);
    // 17 characters but 34 bytes, and a control character: the devices can't take them.
    await send({ ssid: 'ñ'.repeat(17) }).expect(400);
    await send({ ssid: 'a\tb' }).expect(400);
    await send({ password: 'short' }).expect(400);
    await send({ password: 'x'.repeat(64) }).expect(400);
    await send({ password: 'contraseña-wifi' }).expect(400);
    await send({ netmask: '300.0.0.0' }).expect(400);
    expect((await send({ netmask: '255.0.255.0' }).expect(400)).body.code).toBe(
      'INVALID_NETMASK',
    );
    expect(
      (await send({ gateway: '192.168.1.255' }).expect(400)).body.code,
    ).toBe('INVALID_GATEWAY');

    await send({}).expect(201);
    expect((await send({}).expect(409)).body.code).toBe('NETWORK_NAME_TAKEN');
    expect(await ctx.prisma.deviceNetwork.count()).toBe(1);
  });

  it('keeps anchored devices inside: NETWORK_IN_USE on delete, DEVICE_IP_OUTSIDE_NETWORK on a new netmask or gateway', async () => {
    const network = await created(http().post(networks), building);
    await created(http().post(`${contract}/controllers`), {
      name: 'Lobby',
      ipAddress: '192.168.1.200',
      connectivity: 'ble_only',
      networkId: network,
    });

    const inUse = await auth(http().delete(`${networks}/${network}`)).expect(
      409,
    );
    expect(inUse.body.code).toBe('NETWORK_IN_USE');

    for (const change of [
      { netmask: '255.255.255.128' },
      { gateway: '192.168.1.200' },
    ]) {
      const outside = await auth(http().patch(`${networks}/${network}`))
        .send(change)
        .expect(409);
      expect(outside.body.code).toBe('DEVICE_IP_OUTSIDE_NETWORK');
    }
    await auth(http().patch(`${networks}/${network}`))
      .send({ gateway: '192.168.1.254' })
      .expect(200);
    expect(await ctx.prisma.deviceNetwork.count()).toBe(1);
  });

  describe('viewing the password', () => {
    const view = (id: string, body: object) =>
      auth(http().post(`${networks}/${id}/password`)).send(body);

    it('with the right password: the Wi-Fi password, not cached, audited without it', async () => {
      const id = await created(http().post(networks), building);

      const response = await view(id, {
        currentPassword: adminPassword,
      }).expect(200);

      expect(response.headers['cache-control']).toBe('no-store');
      expect(response.body).toEqual({ password: 'wifi-pass-123' });
      const entries = await ctx.prisma.auditLog.findMany({
        where: { action: 'device_network.view_password' },
      });
      expect(entries).toMatchObject([
        { entityType: 'device_network', entityId: id },
      ]);
      expect(
        JSON.stringify(await ctx.prisma.auditLog.findMany()),
      ).not.toContain('wifi-pass-123');
    });

    it('a wrong or missing password: 400 and nothing audited; an unknown network: 404', async () => {
      const id = await created(http().post(networks), building);

      const wrong = await view(id, {
        currentPassword: 'not-my-password',
      }).expect(400);
      expect(wrong.body.code).toBe('WRONG_CURRENT_PASSWORD');
      expect(JSON.stringify(wrong.body)).not.toContain('wifi-pass-123');
      await view(id, {}).expect(400);
      const unknown = await view('00000000-0000-4000-8000-000000000000', {
        currentPassword: adminPassword,
      }).expect(404);
      expect(unknown.body.code).toBe('NETWORK_NOT_FOUND');

      expect(
        await ctx.prisma.auditLog.count({
          where: { action: 'device_network.view_password' },
        }),
      ).toBe(0);
    });

    it('limits password guesses per user', async () => {
      const id = await created(http().post(networks), building);
      const wrong = () => view(id, { currentPassword: 'not-my-password' });

      for (let i = 0; i < 5; i++) await wrong().expect(400);
      await wrong().expect(429);
      await view(id, { currentPassword: adminPassword }).expect(429);
    });
  });

  it('requires a CMS access token', async () => {
    await http().get(networks).expect(401);
    await http().post(networks).send(building).expect(401);
  });
});
