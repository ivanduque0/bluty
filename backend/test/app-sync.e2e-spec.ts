import request from 'supertest';
import {
  createTestApp,
  loginAs,
  resetDatabase,
  seedCmsUser,
  type TestContext,
} from './utils/test-app.js';

describe('App sync (e2e)', () => {
  let ctx: TestContext;
  let cmsToken: string;
  let appToken: string;
  let contract: string;
  let unit: string;
  let membershipId: string;
  let userId: string;
  let mainGate: string;
  let sideDoor: string;
  let controllerSecret: string;

  const http = () => request(ctx.app.getHttpServer());
  const cms = (req: request.Test) =>
    req.set('Authorization', `Bearer ${cmsToken}`);
  const created = async (req: request.Test, body: object = {}) =>
    (await cms(req).send(body).expect(201)).body as {
      id: string;
      secret?: string;
      user?: { id: string };
    };
  const sync = (deviceIdentifier = 'android-id-maria') =>
    http()
      .get('/app/sync')
      .set('Authorization', `Bearer ${appToken}`)
      .set('X-Device-Identifier', deviceIdentifier);

  beforeEach(async () => {
    ctx = await createTestApp();
    await resetDatabase(ctx.prisma);
    // A super admin: the setup installs devices, which only super admins manage.
    const admin = await seedCmsUser(ctx, 'super_admin');
    cmsToken = (await loginAs(ctx, admin)).accessToken;

    contract = `/cms/contracts/${
      (
        await created(http().post('/cms/contracts'), {
          name: 'Torres del Parque',
          timezone: 'America/Caracas',
          maxPrimaryPerUnit: 2,
          maxSecondaryPerUnit: 4,
          maxEmployeePerUnit: 3,
        })
      ).id
    }`;
    mainGate = (
      await created(http().post(`${contract}/gates`), { name: 'Main gate' })
    ).id;
    sideDoor = (
      await created(http().post(`${contract}/gates`), {
        name: 'Side door',
        type: 'pedestrian',
      })
    ).id;
    unit = `${contract}/units/${
      (await created(http().post(`${contract}/units`), { label: 'Apt 4B' })).id
    }`;
    const member = await created(http().post(`${unit}/members`), {
      fullName: 'María Gómez',
      phone: '04121234567',
      role: 'employee',
      schedule: [{ dayOfWeek: 'monday', start: '08:00', end: '17:00' }],
    });
    membershipId = member.id;
    userId = member.user!.id;

    // Links only join devices on the same network (ADR-0014).
    const network = await created(http().post(`${contract}/device-networks`), {
      name: 'Devices',
      ssid: 'bluty-devices',
      password: 'a-wifi-password',
      netmask: '255.255.255.0',
      gateway: '192.168.1.1',
    });
    const controller = await created(http().post(`${contract}/controllers`), {
      name: 'Lobby',
      ipAddress: '192.168.1.10',
      connectivity: 'online',
      networkId: network.id,
    });
    controllerSecret = controller.secret!;
    const actuator = await created(http().post(`${contract}/actuators`), {
      gateId: mainGate,
      ipAddress: '192.168.1.20',
      networkId: network.id,
    });
    await cms(
      http().post(
        `${contract}/controllers/${controller.id}/actuators/${actuator.id}`,
      ),
    ).expect(201);
    await cms(http().put(`${unit}/restrictions/gates/${sideDoor}`)).expect(204);

    appToken = (
      await http()
        .post('/app/auth/login')
        .send({
          phone: '04121234567',
          deviceIdentifier: 'android-id-maria',
          platform: 'android',
        })
        .expect(200)
    ).body.accessToken;
  });

  afterEach(async () => {
    await ctx.app.close();
  });

  it('sends schedules, combined restrictions and controller secrets, uncached', async () => {
    const response = await sync().expect(200);

    expect(response.headers['cache-control']).toBe('no-store');
    expect(response.body).toMatchObject({
      validityDays: 7,
      memberships: [
        {
          id: membershipId,
          role: 'employee',
          suspended: false,
          unit: { label: 'Apt 4B' },
          // The limits: a primary sees how many members of each role remain.
          contract: {
            name: 'Torres del Parque',
            timezone: 'America/Caracas',
            maxPrimaryPerUnit: 2,
            maxSecondaryPerUnit: 4,
            maxEmployeePerUnit: 3,
          },
          scheduleMode: 'scheduled',
          schedule: [{ dayOfWeek: 'monday', start: '08:00', end: '17:00' }],
          access: {
            gates: [
              {
                gateId: mainGate,
                type: 'vehicle',
                allowed: true,
                restrictedAt: null,
              },
              {
                gateId: sideDoor,
                type: 'pedestrian',
                allowed: false,
                restrictedAt: 'unit',
              },
            ],
            services: [
              { service: 'remote_open', allowed: true },
              { service: 'ble_open', allowed: true },
            ],
          },
        },
      ],
      controllers: [
        {
          name: 'Lobby',
          bleName: expect.stringMatching(/^BLUTY-/),
          secret: controllerSecret,
          gateIds: [mainGate],
        },
      ],
    });
  });

  it('records the sync time, shown in the CMS', async () => {
    const { body } = await sync().expect(200);

    const devices = await cms(
      http().get(`/cms/app-users/${userId}/devices`),
    ).expect(200);
    expect(devices.body[0].lastSyncAt).toBe(body.syncedAt);
  });

  it('keeps sending the membership of a suspended member, without secrets', async () => {
    await cms(http().post(`${unit}/members/${membershipId}/suspend`)).expect(
      200,
    );

    const { body } = await sync().expect(200);

    expect(body.memberships).toHaveLength(1);
    expect(body.memberships[0].suspended).toBe(true);
    expect(body.controllers).toEqual([]);
  });

  it('compares the device identifier on the server, never returning it', async () => {
    const { body } = await sync().expect(200);
    expect(JSON.stringify(body)).not.toContain('android-id-maria');

    const mismatch = await sync('another-phone').expect(409);
    expect(mismatch.body.code).toBe('DEVICE_MISMATCH');
    await http()
      .get('/app/sync')
      .set('Authorization', `Bearer ${appToken}`)
      .expect(400);
  });

  it('stops syncing a released device', async () => {
    await cms(http().post(`/cms/app-users/${userId}/devices/release`)).expect(
      204,
    );

    await sync().expect(401);
  });
});
