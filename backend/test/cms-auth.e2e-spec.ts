import { JwtService } from '@nestjs/jwt';
import request from 'supertest';
import {
  createTestApp,
  loginAs,
  resetDatabase,
  seedCmsUser,
  type TestContext,
} from './utils/test-app.js';

describe('CMS authentication (e2e)', () => {
  let ctx: TestContext;
  const http = () => request(ctx.app.getHttpServer());

  beforeEach(async () => {
    ctx = await createTestApp();
    await resetDatabase(ctx.prisma);
  });

  afterEach(async () => {
    await ctx.app.close();
  });

  describe('POST /cms/auth/login', () => {
    it('returns an access token and a refresh token', async () => {
      const admin = await seedCmsUser(ctx, 'super_admin');

      const tokens = await loginAs(ctx, admin);

      expect(tokens.accessToken).toEqual(expect.any(String));
      expect(tokens.refreshToken).toMatch(/^[0-9a-f-]{36}\.[\w-]{43}$/);
      expect(tokens.expiresIn).toBe(900);
    });

    it('accepts the email in any case', async () => {
      const admin = await seedCmsUser(ctx, 'super_admin');

      await http()
        .post('/cms/auth/login')
        .send({ email: admin.email.toUpperCase(), password: admin.password })
        .expect(200);
    });

    it('gives the same error for a wrong password and an unknown email', async () => {
      const admin = await seedCmsUser(ctx, 'super_admin');

      const wrongPassword = await http()
        .post('/cms/auth/login')
        .send({ email: admin.email, password: 'wrong-password' })
        .expect(401);
      const unknownEmail = await http()
        .post('/cms/auth/login')
        .send({ email: 'nobody@bluty.test', password: 'wrong-password' })
        .expect(401);

      expect(wrongPassword.body).toEqual(unknownEmail.body);
    });

    it('rejects deleted users', async () => {
      const admin = await seedCmsUser(ctx, 'super_admin');
      await ctx.prisma.cmsUser.update({
        where: { id: admin.id },
        data: { deletedAt: new Date() },
      });

      await http()
        .post('/cms/auth/login')
        .send({ email: admin.email, password: admin.password })
        .expect(401);
    });

    it('validates the body and rejects unknown fields', async () => {
      await http()
        .post('/cms/auth/login')
        .send({ email: 'not-an-email', password: 'x' })
        .expect(400);
      await http()
        .post('/cms/auth/login')
        .send({ email: 'a@bluty.test', password: 'x', role: 'super_admin' })
        .expect(400);
    });

    it('rate-limits repeated attempts', async () => {
      const attempt = () =>
        http()
          .post('/cms/auth/login')
          .send({ email: 'a@bluty.test', password: 'wrong-password' });

      for (let i = 0; i < 5; i++) await attempt().expect(401);
      await attempt().expect(429);
    });

    it('counts attempts per email, so other admins behind the same IP can still log in', async () => {
      // Every request comes from the CMS server: the same IP for everyone.
      const staff = await seedCmsUser(ctx, 'staff');
      const wrong = () =>
        http()
          .post('/cms/auth/login')
          .send({ email: 'someone@bluty.test', password: 'wrong-password' });

      for (let i = 0; i < 5; i++) await wrong().expect(401);
      await wrong().expect(429);
      // The same email in other letters is the same account.
      await http()
        .post('/cms/auth/login')
        .send({ email: 'SOMEONE@bluty.test', password: 'wrong-password' })
        .expect(429);

      await http()
        .post('/cms/auth/login')
        .send({ email: staff.email, password: staff.password })
        .expect(200);
    });
  });

  describe('browser IP limit', () => {
    const SECRET = process.env.CMS_PROXY_SECRET!;
    const login = (email: string, headers: Record<string, string> = {}) =>
      http()
        .post('/cms/auth/login')
        .set(headers)
        .send({ email, password: 'wrong-password' });
    const viaCms = (ip: string) => ({
      'x-client-ip': ip,
      'x-cms-proxy-secret': SECRET,
    });

    it('caps attempts from one browser across many accounts, through the CMS', async () => {
      // One password tried on many accounts: each email is under its own limit.
      for (let i = 0; i < 20; i++) {
        await login(`user${i}@bluty.test`, viaCms('200.1.1.1')).expect(401);
      }
      await login('user20@bluty.test', viaCms('200.1.1.1')).expect(429);

      // Another admin's browser, through the same CMS server, is not affected.
      await login('user21@bluty.test', viaCms('200.1.1.2')).expect(401);
    });

    it('ignores a browser IP made up by a client calling the API directly', async () => {
      // Without the secret, each made-up IP is ignored: all count against the connection.
      for (let i = 0; i < 20; i++) {
        await login(`user${i}@bluty.test`, {
          'x-client-ip': `1.2.3.${i}`,
        }).expect(401);
      }
      await login('user20@bluty.test', { 'x-client-ip': '9.9.9.9' }).expect(
        429,
      );
    });
  });

  describe('GET /cms/auth/me', () => {
    it('returns the current user without the password hash', async () => {
      const admin = await seedCmsUser(ctx, 'super_admin');
      const { accessToken } = await loginAs(ctx, admin);

      const response = await http()
        .get('/cms/auth/me')
        .set('Authorization', `Bearer ${accessToken}`)
        .expect(200);

      expect(response.body).toMatchObject({
        id: admin.id,
        email: admin.email,
        role: 'super_admin',
      });
      expect(response.body).not.toHaveProperty('passwordHash');
    });

    it('rejects missing, malformed and foreign tokens', async () => {
      await http().get('/cms/auth/me').expect(401);
      await http()
        .get('/cms/auth/me')
        .set('Authorization', 'Bearer not-a-jwt')
        .expect(401);

      // Same secret but a different audience, e.g. a token meant for the mobile app.
      const foreign = await new JwtService().signAsync(
        { sub: 'someone', role: 'super_admin' },
        {
          secret: process.env.CMS_JWT_SECRET,
          audience: 'bluty-app',
          issuer: 'bluty-api',
        },
      );
      await http()
        .get('/cms/auth/me')
        .set('Authorization', `Bearer ${foreign}`)
        .expect(401);
    });
  });

  describe('POST /cms/auth/refresh', () => {
    it('lets many admins renew their sessions at once from the same IP', async () => {
      // More sessions than the per-minute limit, all renewed by the CMS server.
      const sessions = await Promise.all(
        Array.from({ length: 7 }, async (_, i) =>
          loginAs(ctx, await seedCmsUser(ctx, 'staff', `staff${i}@bluty.test`)),
        ),
      );

      for (const { refreshToken } of sessions) {
        await http()
          .post('/cms/auth/refresh')
          .send({ refreshToken })
          .expect(200);
      }
    });

    it('rotates the refresh token', async () => {
      const admin = await seedCmsUser(ctx, 'super_admin');
      const first = await loginAs(ctx, admin);

      const response = await http()
        .post('/cms/auth/refresh')
        .send({ refreshToken: first.refreshToken })
        .expect(200);

      expect(response.body.refreshToken).not.toBe(first.refreshToken);
      expect(response.body.accessToken).toEqual(expect.any(String));
    });

    it('detects reuse of a rotated token and revokes every session', async () => {
      const admin = await seedCmsUser(ctx, 'super_admin');
      const first = await loginAs(ctx, admin);
      const second = (
        await http()
          .post('/cms/auth/refresh')
          .send({ refreshToken: first.refreshToken })
          .expect(200)
      ).body as { refreshToken: string };
      // Long enough ago not to be a race between two requests of the same browser.
      await ctx.prisma.cmsRefreshToken.update({
        where: { id: first.refreshToken.split('.')[0] },
        data: { revokedAt: new Date(Date.now() - 60_000) },
      });

      // An attacker replays the old token...
      await http()
        .post('/cms/auth/refresh')
        .send({ refreshToken: first.refreshToken })
        .expect(401);

      // ...so the legitimate, newer token is revoked too.
      await http()
        .post('/cms/auth/refresh')
        .send({ refreshToken: second.refreshToken })
        .expect(401);
    });

    it('lets one of two simultaneous renewals win, ending no session', async () => {
      const admin = await seedCmsUser(ctx, 'super_admin');
      const first = await loginAs(ctx, admin);
      const renew = (refreshToken: string) =>
        http().post('/cms/auth/refresh').send({ refreshToken });

      const [a, b] = await Promise.all([
        renew(first.refreshToken),
        renew(first.refreshToken),
      ]);
      // And a late retry of the same request, still seconds after the rotation.
      const late = await renew(first.refreshToken).expect(401);

      const winner = [a, b].find((r) => r.status === 200);
      const loser = [a, b].find((r) => r.status === 401);
      expect(winner).toBeDefined();
      expect(loser?.body.code).toBe('REFRESH_TOKEN_JUST_ROTATED');
      expect(late.body.code).toBe('REFRESH_TOKEN_JUST_ROTATED');
      await renew(winner!.body.refreshToken).expect(200);
    });

    it('rejects malformed and unknown tokens', async () => {
      await http()
        .post('/cms/auth/refresh')
        .send({ refreshToken: 'garbage' })
        .expect(401);
      await http()
        .post('/cms/auth/refresh')
        .send({
          refreshToken: `3f1c2a9e-8b7d-4c6a-9e1f-2b3c4d5e6f70.${'a'.repeat(43)}`,
        })
        .expect(401);
    });

    it('rejects expired tokens', async () => {
      const admin = await seedCmsUser(ctx, 'super_admin');
      const { refreshToken } = await loginAs(ctx, admin);
      await ctx.prisma.cmsRefreshToken.updateMany({
        data: { expiresAt: new Date(Date.now() - 1000) },
      });

      await http().post('/cms/auth/refresh').send({ refreshToken }).expect(401);
    });
  });

  describe('POST /cms/auth/logout', () => {
    it('revokes the refresh token', async () => {
      const admin = await seedCmsUser(ctx, 'super_admin');
      const { refreshToken } = await loginAs(ctx, admin);

      await http().post('/cms/auth/logout').send({ refreshToken }).expect(204);
      await http().post('/cms/auth/refresh').send({ refreshToken }).expect(401);
    });

    it('does not reveal whether a token exists', async () => {
      await http()
        .post('/cms/auth/logout')
        .send({ refreshToken: 'garbage' })
        .expect(204);
    });
  });
});
