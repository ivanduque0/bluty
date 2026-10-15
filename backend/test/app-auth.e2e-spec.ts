import request from 'supertest';
import {
  createTestApp,
  loginAs,
  resetDatabase,
  seedCmsUser,
  type TestContext,
} from './utils/test-app.js';

interface AppTokens {
  accessToken: string;
  refreshToken: string;
}

describe('App auth (e2e)', () => {
  let ctx: TestContext;
  let cmsToken: string;
  let unit: string;
  let membershipId: string;
  let userId: string;

  const http = () => request(ctx.app.getHttpServer());
  const cms = (req: request.Test) =>
    req.set('Authorization', `Bearer ${cmsToken}`);
  const bearer = (req: request.Test, token: string) =>
    req.set('Authorization', `Bearer ${token}`);

  const fromMariasPhone = {
    phone: '0412-123-4567',
    deviceIdentifier: 'android-id-maria',
    deviceName: 'Pixel de María',
    platform: 'android',
  };
  const login = (body: object = fromMariasPhone) =>
    http().post('/app/auth/login').send(body);

  beforeEach(async () => {
    ctx = await createTestApp();
    await resetDatabase(ctx.prisma);
    const staff = await seedCmsUser(ctx, 'staff');
    cmsToken = (await loginAs(ctx, staff)).accessToken;

    const contract = await cms(http().post('/cms/contracts'))
      .send({ name: 'Torres del Parque', timezone: 'America/Caracas' })
      .expect(201);
    const created = await cms(
      http().post(`/cms/contracts/${contract.body.id}/units`),
    )
      .send({ label: 'Apt 4B' })
      .expect(201);
    unit = `/cms/contracts/${contract.body.id}/units/${created.body.id}`;
    const member = await cms(http().post(`${unit}/members`))
      .send({ fullName: 'María Gómez', phone: '04121234567', role: 'employee' })
      .expect(201);
    membershipId = member.body.id;
    userId = member.body.user.id;
  });

  afterEach(async () => {
    await ctx.app.close();
  });

  it('binds the phone on first login and returns the profile, without the identifier', async () => {
    const tokens = (await login().expect(200)).body as AppTokens;

    const me = await bearer(http().get('/app/me'), tokens.accessToken).expect(
      200,
    );
    expect(me.body).toEqual({
      user: {
        id: userId,
        fullName: 'María Gómez',
        phone: '+584121234567',
        email: null,
      },
      device: {
        id: expect.any(String),
        name: 'Pixel de María',
        platform: 'android',
        boundAt: expect.any(String),
      },
      memberships: [
        {
          id: membershipId,
          role: 'employee',
          suspended: false,
          unit: { id: expect.any(String), label: 'Apt 4B' },
          contract: {
            id: expect.any(String),
            name: 'Torres del Parque',
            timezone: 'America/Caracas',
          },
        },
      ],
    });
    expect(JSON.stringify(me.body)).not.toContain('android-id-maria');
  });

  it('only accepts the bound phone until the CMS releases it, which ends its sessions at once', async () => {
    const first = (await login().expect(200)).body as AppTokens;
    const stranger = { ...fromMariasPhone, deviceIdentifier: 'stranger-phone' };

    const mismatch = await login(stranger).expect(409);
    expect(mismatch.body.code).toBe('DEVICE_MISMATCH');
    await login().expect(200);

    await cms(http().post(`/cms/app-users/${userId}/devices/release`)).expect(
      204,
    );
    // The access token is still within its 15 minutes, but the device is no longer bound.
    await bearer(http().get('/app/me'), first.accessToken).expect(401);
    await http()
      .post('/app/auth/refresh')
      .send({
        refreshToken: first.refreshToken,
        deviceIdentifier: 'android-id-maria',
      })
      .expect(401);

    await login(stranger).expect(200);
    const devices = await cms(
      http().get(`/cms/app-users/${userId}/devices`),
    ).expect(200);
    expect(devices.body).toMatchObject([
      { platform: 'android', releasedAt: null },
      { name: 'Pixel de María', releasedAt: expect.any(String) },
    ]);
    expect(JSON.stringify(devices.body)).not.toContain('android-id-maria');
    expect(
      await ctx.prisma.auditLog.count({
        where: { action: 'user_device.release' },
      }),
    ).toBe(1);
  });

  it('serialises concurrent first logins: only one phone gets bound', async () => {
    const responses = await Promise.all(
      ['phone-aaa', 'phone-bbb', 'phone-ccc'].map((deviceIdentifier) =>
        login({ ...fromMariasPhone, deviceIdentifier }),
      ),
    );

    expect(responses.map((r) => r.status).sort()).toEqual([200, 409, 409]);
    expect(await ctx.prisma.userDevice.count()).toBe(1);
  });

  it('rotates refresh tokens, checks the device identifier and detects reuse', async () => {
    const first = (await login().expect(200)).body as AppTokens;
    const refresh = (refreshToken: string, deviceIdentifier: string) =>
      http().post('/app/auth/refresh').send({ refreshToken, deviceIdentifier });

    const wrongPhone = await refresh(first.refreshToken, 'other-phone').expect(
      409,
    );
    expect(wrongPhone.body.code).toBe('DEVICE_MISMATCH');

    const second = (
      await refresh(first.refreshToken, 'android-id-maria').expect(200)
    ).body as AppTokens;
    await bearer(http().get('/app/me'), second.accessToken).expect(200);

    // Seconds later it's a race between two renewals: refused, nothing revoked.
    await refresh(first.refreshToken, 'android-id-maria').expect(401);
    const third = (
      await refresh(second.refreshToken, 'android-id-maria').expect(200)
    ).body as AppTokens;

    // Later, reusing the rotated token means it was copied: the new one is revoked too.
    await ctx.prisma.appRefreshToken.update({
      where: { id: first.refreshToken.split('.')[0] },
      data: { revokedAt: new Date(Date.now() - 60_000) },
    });
    await refresh(first.refreshToken, 'android-id-maria').expect(401);
    await refresh(third.refreshToken, 'android-id-maria').expect(401);
  });

  it('lets suspended members in, and keeps out removed ones and unknown numbers', async () => {
    await cms(http().post(`${unit}/members/${membershipId}/suspend`)).expect(
      200,
    );
    const tokens = (await login().expect(200)).body as AppTokens;
    const me = await bearer(http().get('/app/me'), tokens.accessToken).expect(
      200,
    );
    expect(me.body.memberships[0].suspended).toBe(true);

    await cms(http().delete(`${unit}/members/${membershipId}`)).expect(204);
    const removed = await login().expect(401);
    expect(removed.body.code).toBe('NOT_REGISTERED');

    const unknown = await login({
      ...fromMariasPhone,
      phone: '04149999999',
    }).expect(401);
    expect(unknown.body.code).toBe('NOT_REGISTERED');
  });

  it('logs out without unbinding the phone', async () => {
    const tokens = (await login().expect(200)).body as AppTokens;

    await http()
      .post('/app/auth/logout')
      .send({ refreshToken: tokens.refreshToken })
      .expect(204);

    await http()
      .post('/app/auth/refresh')
      .send({
        refreshToken: tokens.refreshToken,
        deviceIdentifier: 'android-id-maria',
      })
      .expect(401);
    await login({ ...fromMariasPhone, deviceIdentifier: 'other-phone' }).expect(
      409,
    );
  });

  it('keeps CMS and app tokens apart', async () => {
    const app = (await login().expect(200)).body as AppTokens;

    await bearer(http().get('/app/me'), cmsToken).expect(401);
    await bearer(http().get('/cms/auth/me'), app.accessToken).expect(401);
  });

  it('validates the login body', async () => {
    await login({ ...fromMariasPhone, platform: 'windows' }).expect(400);
    await login({ ...fromMariasPhone, deviceIdentifier: 'short' }).expect(400);
    const invalidPhone = await login({
      ...fromMariasPhone,
      phone: '123',
    }).expect(400);
    expect(invalidPhone.body.code).toBe('INVALID_PHONE');
  });
});
