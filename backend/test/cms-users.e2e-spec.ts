import request from 'supertest';
import {
  createTestApp,
  loginAs,
  resetDatabase,
  seedCmsUser,
  type SeededCmsUser,
  type TestContext,
} from './utils/test-app.js';

describe('CMS users (e2e)', () => {
  let ctx: TestContext;
  let superAdmin: SeededCmsUser;
  let staff: SeededCmsUser;
  let superAdminToken: string;
  let staffToken: string;

  const http = () => request(ctx.app.getHttpServer());
  const newUser = {
    email: 'New.Staff@Bluty.test',
    fullName: '  New Staff  ',
    role: 'staff',
    password: 'a-strong-initial-password',
  };

  beforeEach(async () => {
    ctx = await createTestApp();
    await resetDatabase(ctx.prisma);
    superAdmin = await seedCmsUser(ctx, 'super_admin');
    staff = await seedCmsUser(ctx, 'staff');
    superAdminToken = (await loginAs(ctx, superAdmin)).accessToken;
    staffToken = (await loginAs(ctx, staff)).accessToken;
  });

  afterEach(async () => {
    await ctx.app.close();
  });

  it('requires authentication', async () => {
    await http().get('/cms/users').expect(401);
  });

  it('lets any CMS user list accounts', async () => {
    const response = await http()
      .get('/cms/users')
      .set('Authorization', `Bearer ${staffToken}`)
      .expect(200);

    expect(response.body).toHaveLength(2);
  });

  describe('POST /cms/users', () => {
    it('lets a super admin create an account, normalised and audited', async () => {
      const response = await http()
        .post('/cms/users')
        .set('Authorization', `Bearer ${superAdminToken}`)
        .send(newUser)
        .expect(201);

      expect(response.body).toMatchObject({
        email: 'new.staff@bluty.test',
        fullName: 'New Staff',
        role: 'staff',
      });
      expect(response.body).not.toHaveProperty('passwordHash');

      const audit = await ctx.prisma.auditLog.findMany();
      expect(audit).toEqual([
        expect.objectContaining({
          actorType: 'cms_user',
          actorId: superAdmin.id,
          action: 'cms_user.create',
          entityId: response.body.id,
        }),
      ]);

      // The new account can log in.
      await http()
        .post('/cms/auth/login')
        .send({ email: 'new.staff@bluty.test', password: newUser.password })
        .expect(200);
    });

    it('forbids staff from creating accounts', async () => {
      await http()
        .post('/cms/users')
        .set('Authorization', `Bearer ${staffToken}`)
        .send(newUser)
        .expect(403);
    });

    it('rejects a duplicate email', async () => {
      const response = await http()
        .post('/cms/users')
        .set('Authorization', `Bearer ${superAdminToken}`)
        .send({ ...newUser, email: staff.email })
        .expect(409);

      expect(response.body.code).toBe('EMAIL_TAKEN');
    });

    it('rejects weak passwords and invalid roles', async () => {
      await http()
        .post('/cms/users')
        .set('Authorization', `Bearer ${superAdminToken}`)
        .send({ ...newUser, password: 'short' })
        .expect(400);
      await http()
        .post('/cms/users')
        .set('Authorization', `Bearer ${superAdminToken}`)
        .send({ ...newUser, role: 'root' })
        .expect(400);
    });
  });

  describe('DELETE /cms/users/:id', () => {
    it('soft-deletes the account, revokes its sessions and audits it', async () => {
      const { refreshToken } = await loginAs(ctx, staff);

      await http()
        .delete(`/cms/users/${staff.id}`)
        .set('Authorization', `Bearer ${superAdminToken}`)
        .expect(204);

      const row = await ctx.prisma.cmsUser.findUnique({
        where: { id: staff.id },
      });
      expect(row?.deletedAt).toBeInstanceOf(Date);
      await http().post('/cms/auth/refresh').send({ refreshToken }).expect(401);
      await http()
        .post('/cms/auth/login')
        .send({ email: staff.email, password: staff.password })
        .expect(401);
      expect(
        await ctx.prisma.auditLog.count({
          where: { action: 'cms_user.delete', entityId: staff.id },
        }),
      ).toBe(1);
    });

    it('forbids staff from deleting accounts', async () => {
      await http()
        .delete(`/cms/users/${superAdmin.id}`)
        .set('Authorization', `Bearer ${staffToken}`)
        .expect(403);
    });

    it('does not let a super admin delete themselves', async () => {
      const response = await http()
        .delete(`/cms/users/${superAdmin.id}`)
        .set('Authorization', `Bearer ${superAdminToken}`)
        .expect(400);

      expect(response.body.code).toBe('CANNOT_DELETE_SELF');
    });

    it('returns 404 for unknown accounts and 400 for invalid ids', async () => {
      await http()
        .delete('/cms/users/3f1c2a9e-8b7d-4c6a-9e1f-2b3c4d5e6f70')
        .set('Authorization', `Bearer ${superAdminToken}`)
        .expect(404);
      await http()
        .delete('/cms/users/not-a-uuid')
        .set('Authorization', `Bearer ${superAdminToken}`)
        .expect(400);
    });
  });

  describe('POST /cms/users/me/password', () => {
    const NEW_PASSWORD = 'a-brand-new-password';
    const change = (token: string, body: object) =>
      http()
        .post('/cms/users/me/password')
        .set('Authorization', `Bearer ${token}`)
        .send(body);
    const refresh = (refreshToken: string) =>
      http().post('/cms/auth/refresh').send({ refreshToken });

    it('changes it, ends the other sessions and returns a fresh one', async () => {
      const laptop = await loginAs(ctx, staff);

      const response = await change(laptop.accessToken, {
        currentPassword: staff.password,
        newPassword: NEW_PASSWORD,
      }).expect(200);

      // Every earlier session is gone; the returned one works, even after another
      // browser tried its old token (that's not a stolen token: it was never rotated).
      await refresh(laptop.refreshToken).expect(401);
      await refresh(response.body.refreshToken).expect(200);
      await http()
        .post('/cms/auth/login')
        .send({ email: staff.email, password: staff.password })
        .expect(401);
      await http()
        .post('/cms/auth/login')
        .send({ email: staff.email, password: NEW_PASSWORD })
        .expect(200);
      expect(
        await ctx.prisma.auditLog.count({
          where: { action: 'cms_user.change_password', entityId: staff.id },
        }),
      ).toBe(1);
    });

    it('refuses a wrong current password with a 400, keeping the session', async () => {
      const response = await change(staffToken, {
        currentPassword: 'not-my-password',
        newPassword: NEW_PASSWORD,
      }).expect(400);

      expect(response.body.code).toBe('WRONG_CURRENT_PASSWORD');
      await http()
        .get('/cms/auth/me')
        .set('Authorization', `Bearer ${staffToken}`)
        .expect(200);
    });

    it('limits wrong current passwords per user, not for everyone', async () => {
      const wrong = () =>
        change(staffToken, {
          currentPassword: 'not-my-password',
          newPassword: NEW_PASSWORD,
        });

      for (let i = 0; i < 5; i++) await wrong().expect(400);
      await wrong().expect(429);

      // Another admin, same IP (the CMS server), is not affected.
      await change(superAdminToken, {
        currentPassword: superAdmin.password,
        newPassword: NEW_PASSWORD,
      }).expect(200);
    });

    it('validates the new password', async () => {
      await change(staffToken, {
        currentPassword: staff.password,
        newPassword: 'short',
      }).expect(400);
      const same = await change(staffToken, {
        currentPassword: staff.password,
        newPassword: staff.password,
      }).expect(400);
      expect(same.body.code).toBe('PASSWORD_UNCHANGED');
    });
  });

  describe('PUT /cms/users/:id/password', () => {
    const NEW_PASSWORD = 'set-by-the-admin-123';
    const setPassword = (
      token: string,
      id: string,
      newPassword = NEW_PASSWORD,
    ) =>
      http()
        .put(`/cms/users/${id}/password`)
        .set('Authorization', `Bearer ${token}`)
        .send({ newPassword });

    it("lets a super admin set someone's password, ending their sessions", async () => {
      const staffSession = await loginAs(ctx, staff);

      await setPassword(superAdminToken, staff.id).expect(204);

      await http()
        .post('/cms/auth/refresh')
        .send({ refreshToken: staffSession.refreshToken })
        .expect(401);
      await http()
        .post('/cms/auth/login')
        .send({ email: staff.email, password: NEW_PASSWORD })
        .expect(200);
      expect(
        await ctx.prisma.auditLog.count({
          where: {
            action: 'cms_user.reset_password',
            actorId: superAdmin.id,
            entityId: staff.id,
          },
        }),
      ).toBe(1);
    });

    it('forbids staff', async () => {
      await setPassword(staffToken, superAdmin.id).expect(403);
    });

    it('refuses your own account, which needs the current password', async () => {
      const response = await setPassword(superAdminToken, superAdmin.id).expect(
        400,
      );
      expect(response.body.code).toBe('CANNOT_RESET_OWN_PASSWORD');
    });

    it('validates the password and the user', async () => {
      await setPassword(superAdminToken, staff.id, 'short').expect(400);
      await setPassword(
        superAdminToken,
        '00000000-0000-4000-8000-000000000000',
      ).expect(404);
    });
  });
});
