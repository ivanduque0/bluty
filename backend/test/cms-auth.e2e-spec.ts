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
