import request from 'supertest';
import {
  createTestApp,
  loginAs,
  resetDatabase,
  seedCmsUser,
  type TestContext,
} from './utils/test-app.js';

describe('Self-management from the app (e2e)', () => {
  let ctx: TestContext;
  let cmsToken: string;
  let ownerToken: string;
  let cmsUnit: string;
  let appUnit: string;
  let gateId: string;
  let ownerId: string;

  const http = () => request(ctx.app.getHttpServer());
  const cms = (req: request.Test) =>
    req.set('Authorization', `Bearer ${cmsToken}`);
  const asOwner = (req: request.Test) =>
    req.set('Authorization', `Bearer ${ownerToken}`);

  const addFromCms = async (body: object) =>
    (
      await cms(http().post(`${cmsUnit}/members`))
        .send(body)
        .expect(201)
    ).body as { id: string; user: { id: string } };
  const appLogin = async (phone: string, deviceIdentifier: string) =>
    (
      await http()
        .post('/app/auth/login')
        .send({ phone, deviceIdentifier, platform: 'android' })
        .expect(200)
    ).body.accessToken as string;

  beforeEach(async () => {
    ctx = await createTestApp();
    await resetDatabase(ctx.prisma);
    const staff = await seedCmsUser(ctx, 'staff');
    cmsToken = (await loginAs(ctx, staff)).accessToken;

    const contract = await cms(http().post('/cms/contracts'))
      .send({ name: 'Torres del Parque', timezone: 'America/Caracas' })
      .expect(201);
    const unit = await cms(
      http().post(`/cms/contracts/${contract.body.id}/units`),
    )
      .send({ label: 'Apt 4B' })
      .expect(201);
    gateId = (
      await cms(http().post(`/cms/contracts/${contract.body.id}/gates`))
        .send({ name: 'Main gate' })
        .expect(201)
    ).body.id;
    cmsUnit = `/cms/contracts/${contract.body.id}/units/${unit.body.id}`;
    appUnit = `/app/contracts/${contract.body.id}/units/${unit.body.id}`;

    ownerId = (
      await addFromCms({
        fullName: 'Ana Ruiz',
        phone: '04121111111',
        role: 'primary',
      })
    ).id;
    ownerToken = await appLogin('04121111111', 'owner-android-id');
  });

  afterEach(async () => {
    await ctx.app.close();
  });

  describe('adding members by phone', () => {
    it('shows a partial name in the app and the full name in the CMS', async () => {
      await addFromCms({
        fullName: 'Luisa Mora Díaz',
        phone: '04122222222',
        role: 'employee',
      });

      const app = await asOwner(
        http().get(`${appUnit}/members/lookup?phone=0412-222-2222`),
      ).expect(200);
      const panel = await cms(
        http().get(`${cmsUnit}/members/lookup?phone=0412-222-2222`),
      ).expect(200);
      const unknown = await asOwner(
        http().get(`${appUnit}/members/lookup?phone=04123333333`),
      ).expect(200);

      expect(app.body).toEqual({
        phone: '+584122222222',
        existingUserName: 'Luisa M.',
        alreadyInUnit: true,
      });
      expect(panel.body.existingUserName).toBe('Luisa Mora Díaz');
      expect(unknown.body).toEqual({
        phone: '+584123333333',
        existingUserName: null,
        alreadyInUnit: false,
      });
    });

    it('limits phone lookups to 20 per hour per user', async () => {
      for (let i = 0; i < 20; i++) {
        await asOwner(
          http().get(`${appUnit}/members/lookup?phone=04120000000`),
        ).expect(200);
      }
      await asOwner(
        http().get(`${appUnit}/members/lookup?phone=04120000000`),
      ).expect(429);
    });

    it('adds employees, asking a name only for new phones, audited as the primary', async () => {
      const missingName = await asOwner(http().post(`${appUnit}/members`))
        .send({ phone: '04124444444', role: 'employee' })
        .expect(400);
      expect(missingName.body.code).toBe('FULL_NAME_REQUIRED');

      const created = await asOwner(http().post(`${appUnit}/members`))
        .send({
          fullName: 'Pedro Pérez',
          phone: '04124444444',
          role: 'employee',
        })
        .expect(201);
      expect(created.body.user.fullName).toBe('Pedro Pérez');

      expect(
        await ctx.prisma.auditLog.findFirst({
          where: { action: 'membership.create', entityId: created.body.id },
          select: { actorType: true, actorId: true },
        }),
      ).toEqual({ actorType: 'member', actorId: ownerId });
    });
  });

  describe('limits of what a primary can do', () => {
    it('leaves primary members to the CMS', async () => {
      const coOwner = await addFromCms({
        fullName: 'Juan Ruiz',
        phone: '04125555555',
        role: 'primary',
      });

      const addPrimary = await asOwner(http().post(`${appUnit}/members`))
        .send({ fullName: 'Otro', phone: '04126666666', role: 'primary' })
        .expect(403);
      expect(addPrimary.body.code).toBe('MEMBER_NOT_MANAGEABLE');
      await asOwner(http().delete(`${appUnit}/members/${coOwner.id}`)).expect(
        403,
      );
      await asOwner(
        http().put(
          `${appUnit}/members/${coOwner.id}/restrictions/gates/${gateId}`,
        ),
      ).expect(403);

      const list = await asOwner(http().get(`${appUnit}/members`)).expect(200);
      expect(list.body).toHaveLength(2);
    });

    it('rejects members who are not primary, and suspended primaries', async () => {
      await addFromCms({
        fullName: 'Pedro Pérez',
        phone: '04124444444',
        role: 'secondary',
      });
      const secondaryToken = await appLogin('04124444444', 'second-android-id');

      const notPrimary = await http()
        .get(`${appUnit}/members`)
        .set('Authorization', `Bearer ${secondaryToken}`)
        .expect(403);
      expect(notPrimary.body.code).toBe('NOT_PRIMARY_OF_UNIT');

      await cms(http().post(`${cmsUnit}/members/${ownerId}/suspend`)).expect(
        200,
      );
      await asOwner(http().get(`${appUnit}/members`)).expect(403);
    });

    it('can’t reactivate a member the administration suspended', async () => {
      const employee = await addFromCms({
        fullName: 'Pedro Pérez',
        phone: '04124444444',
        role: 'employee',
      });
      const suspended = await cms(
        http().post(`${cmsUnit}/members/${employee.id}/suspend`),
      ).expect(200);
      expect(suspended.body.suspendedBy).toBe('cms_user');

      const response = await asOwner(
        http().post(`${appUnit}/members/${employee.id}/reactivate`),
      ).expect(403);
      expect(response.body.code).toBe('SET_BY_ADMINISTRATION');
    });
  });

  it('restricts a member’s gates, without lifting the administration’s restrictions', async () => {
    const employee = await addFromCms({
      fullName: 'Pedro Pérez',
      phone: '04124444444',
      role: 'employee',
    });
    const restrictions = `${appUnit}/members/${employee.id}/restrictions`;
    await cms(
      http().put(
        `${cmsUnit}/members/${employee.id}/restrictions/services/remote_open`,
      ),
    ).expect(204);

    await asOwner(http().put(`${restrictions}/gates/${gateId}`)).expect(204);
    const list = await asOwner(http().get(restrictions)).expect(200);
    expect(list.body).toMatchObject({
      gates: [{ gateId, createdByType: 'member', createdById: ownerId }],
      services: [{ service: 'remote_open', createdByType: 'cms_user' }],
    });

    const lift = await asOwner(
      http().delete(`${restrictions}/services/remote_open`),
    ).expect(403);
    expect(lift.body.code).toBe('SET_BY_ADMINISTRATION');
    await asOwner(http().delete(`${restrictions}/gates/${gateId}`)).expect(204);
  });
});
