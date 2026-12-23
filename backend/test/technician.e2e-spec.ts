import { readFileSync } from 'node:fs';
import request from 'supertest';
import {
  createTestApp,
  loginAs,
  resetDatabase,
  seedCmsUser,
  type SeededCmsUser,
  type TestContext,
} from './utils/test-app.js';

/** All a technician may call: what the board programmer (firmware/programmer) needs. */
const ALLOWED = [
  'GET /cms/contracts',
  'GET /cms/contracts/{contractId}/gates',
  'GET /cms/contracts/{contractId}/device-networks',
  'GET /cms/contracts/{contractId}/controllers',
  'GET /cms/contracts/{contractId}/controllers/{controllerId}/actuators',
  'POST /cms/contracts/{contractId}/controllers/{controllerId}/provisioning',
  'GET /cms/contracts/{contractId}/actuators',
  'POST /cms/contracts/{contractId}/actuators/{actuatorId}/provisioning',
];

const { paths } = JSON.parse(readFileSync('openapi.json', 'utf8')) as {
  paths: Record<string, Record<string, unknown>>;
};
const cmsRoutes = Object.entries(paths)
  .filter(
    ([path]) => path.startsWith('/cms/') && !path.startsWith('/cms/auth/'),
  )
  .flatMap(([path, methods]) =>
    Object.keys(methods).map((method) => `${method.toUpperCase()} ${path}`),
  );

describe('Technicians (e2e)', () => {
  let ctx: TestContext;
  let technician: SeededCmsUser;
  let token: string;

  const call = (route: string, bearer = token) => {
    const [method, path] = route.split(' ');
    const url = path.replace(
      /\{\w+\}/g,
      '4e6f8a0b-2c4d-4e6f-8a0b-2c4d6e8f0a1b',
    );
    return request(ctx.app.getHttpServer())
      [method.toLowerCase() as 'get'](url)
      .set('Authorization', `Bearer ${bearer}`);
  };

  beforeEach(async () => {
    ctx = await createTestApp();
    await resetDatabase(ctx.prisma);
    technician = await seedCmsUser(ctx, 'technician');
    token = (await loginAs(ctx, technician)).accessToken;
  });

  afterEach(async () => {
    await ctx.app.close();
  });

  it('reaches only the routes the programmer needs, of every CMS route', async () => {
    const reached: string[] = [];
    for (const route of cmsRoutes) {
      const { status } = await call(route);
      expect(status, route).not.toBe(401);
      if (status !== 403) reached.push(route);
    }

    expect(cmsRoutes.length).toBeGreaterThan(ALLOWED.length);
    expect(reached.sort()).toEqual([...ALLOWED].sort());
  });

  it('knows its own role, which the CMS and the programmer check on login', async () => {
    const me = await call('GET /cms/auth/me').expect(200);

    expect(me.body).toMatchObject({ role: 'technician' });
  });

  it("reads a board's data with its own password, audited as the technician", async () => {
    const admin = (await loginAs(ctx, await seedCmsUser(ctx, 'super_admin')))
      .accessToken;
    const create = async (path: string, body: object) =>
      (
        (await call(`POST ${path}`, admin).send(body).expect(201)).body as {
          id: string;
        }
      ).id;
    const contract = `/cms/contracts/${await create('/cms/contracts', {
      name: 'Torres del Parque',
      timezone: 'America/Caracas',
    })}`;
    const networkId = await create(`${contract}/device-networks`, {
      name: 'Building',
      ssid: 'bluty-building',
      password: 'wifi-pass-123',
      netmask: '255.255.255.0',
      gateway: '192.168.1.1',
    });
    const controller = await create(`${contract}/controllers`, {
      name: 'Lobby',
      ipAddress: '192.168.1.10',
      connectivity: 'online',
      networkId,
    });
    const provisioning = `POST ${contract}/controllers/${controller}/provisioning`;

    await call(provisioning).send({ currentPassword: 'wrong' }).expect(400);
    const data = await call(provisioning)
      .send({ currentPassword: technician.password })
      .expect(200);

    expect(data.body).toMatchObject({ controllerId: controller });
    const [entry] = await ctx.prisma.auditLog.findMany({
      where: { actorId: technician.id },
    });
    expect(entry).toMatchObject({ entityId: controller });
  });
});
