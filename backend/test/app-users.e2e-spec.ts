import request from 'supertest';
import {
  createTestApp,
  loginAs,
  resetDatabase,
  seedCmsUser,
  type TestContext,
} from './utils/test-app.js';

describe('App users (e2e)', () => {
  let ctx: TestContext;
  let token: string;
  let torresId: string;

  const http = () => request(ctx.app.getHttpServer());
  const auth = (req: request.Test) =>
    req.set('Authorization', `Bearer ${token}`);
  const created = async (path: string, body: object) =>
    (
      (await auth(http().post(path)).send(body).expect(201)).body as {
        id: string;
      }
    ).id;
  type Row = {
    fullName: string;
    unitLabel: string;
    contractName: string;
    role: string;
  };
  const list = async (query: Record<string, string | number> = {}) =>
    (await auth(http().get('/cms/app-users').query(query)).expect(200))
      .body as {
      items: Row[];
      nextCursor: string | null;
    };
  const names = async (query: Record<string, string | number> = {}) =>
    (await list(query)).items.map((row) => row.fullName);

  beforeEach(async () => {
    ctx = await createTestApp();
    await resetDatabase(ctx.prisma);
    // Staff can search app users: it's day-to-day operations.
    token = (await loginAs(ctx, await seedCmsUser(ctx, 'staff'))).accessToken;

    torresId = await created('/cms/contracts', {
      name: 'Torres del Parque',
      timezone: 'America/Caracas',
    });
    const contract = `/cms/contracts/${torresId}`;
    const other = `/cms/contracts/${await created('/cms/contracts', {
      name: 'Residencias El Sol',
      timezone: 'America/Caracas',
    })}`;
    const sol1 = `${other}/units/${await created(`${other}/units`, { label: 'Casa 1' })}`;
    const apt4b = `${contract}/units/${await created(`${contract}/units`, { label: 'Apt 4B' })}`;
    const apt5a = `${contract}/units/${await created(`${contract}/units`, { label: 'Apt 5A' })}`;
    const add = (unit: string, fullName: string, phone: string, role: string) =>
      created(`${unit}/members`, { fullName, phone, role });

    await add(apt4b, 'María Gómez', '04121234567', 'primary');
    // The same person in a second unit: one person, two memberships.
    await add(apt5a, 'María Gómez', '04121234567', 'employee');
    await add(apt4b, 'Pedro Pérez', '04129876543', 'secondary');
    // Only in the other building.
    await add(sol1, 'Luis Rojas', '04245556677', 'primary');
    await add(apt5a, 'Ana Álvarez', '04141112233', 'secondary');
    // Removed from her only unit: no membership left to list.
    const anaUnit = await auth(http().get(`${apt5a}/members`)).expect(200);
    const ana = (
      anaUnit.body as { id: string; user: { fullName: string } }[]
    ).find((member) => member.user.fullName === 'Ana Álvarez')!;
    await auth(http().delete(`${apt5a}/members/${ana.id}`)).expect(204);
  });

  afterEach(async () => {
    await ctx.app.close();
  });

  it('requires a CMS access token', async () => {
    await http().get('/cms/app-users').expect(401);
  });

  it('lists nothing until a search or a contract is given', async () => {
    expect(await list()).toEqual({ items: [], nextCursor: null });
  });

  it('lists each membership as its own row, alphabetically by person', async () => {
    const { items } = await list({ contractId: torresId });

    // María is in two units: two rows. Ana was removed from her only unit: none.
    expect(items.map((row) => row.fullName)).toEqual([
      'María Gómez',
      'María Gómez',
      'Pedro Pérez',
    ]);
    const maria = items.filter((row) => row.fullName === 'María Gómez');
    expect(maria).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          unitLabel: 'Apt 4B',
          role: 'primary',
          contractName: 'Torres del Parque',
        }),
        expect.objectContaining({
          unitLabel: 'Apt 5A',
          role: 'employee',
          contractName: 'Torres del Parque',
        }),
      ]),
    );
    expect(await list({ search: 'luis' })).toMatchObject({
      items: [{ unitLabel: 'Casa 1', contractName: 'Residencias El Sol' }],
    });
  });

  it('finds people by name, without accents or case, or by phone in any format', async () => {
    expect(await names({ search: 'MARIA' })).toEqual([
      'María Gómez',
      'María Gómez',
    ]);
    expect(await names({ search: 'perez' })).toEqual(['Pedro Pérez']);
    expect(await names({ search: '0412-987' })).toEqual(['Pedro Pérez']);
    expect(await names({ search: '+58 424 5556677' })).toEqual(['Luis Rojas']);
    expect(await names({ search: 'alvarez' })).toEqual([]);
  });

  it("narrows to a contract's memberships, combined with the search", async () => {
    expect(await names({ contractId: torresId })).toEqual([
      'María Gómez',
      'María Gómez',
      'Pedro Pérez',
    ]);
    expect(await names({ contractId: torresId, search: 'pedro' })).toEqual([
      'Pedro Pérez',
    ]);
    await auth(
      http().get('/cms/app-users').query({ contractId: 'not-a-uuid' }),
    ).expect(400);
  });

  it('pages with a cursor, also between the rows of one person', async () => {
    const first = await list({ contractId: torresId, limit: 2 });
    const second = await list({
      contractId: torresId,
      limit: 2,
      cursor: first.nextCursor!,
    });

    expect(first.items.map((row) => row.fullName)).toEqual([
      'María Gómez',
      'María Gómez',
    ]);
    expect(second.items.map((row) => row.fullName)).toEqual(['Pedro Pérez']);
    expect(second.nextCursor).toBeNull();
  });

  it('splits one person between pages without repeating or losing a row', async () => {
    const first = await list({ search: 'maria', limit: 1 });
    const second = await list({
      search: 'maria',
      limit: 1,
      cursor: first.nextCursor!,
    });

    expect(
      [...first.items, ...second.items].map((row) => row.unitLabel).sort(),
    ).toEqual(['Apt 4B', 'Apt 5A']);
  });

  it('validates the query', async () => {
    await auth(http().get('/cms/app-users').query({ search: 'x' })).expect(400);
    const bad = await auth(
      http().get('/cms/app-users').query({ search: 'ma', cursor: 'garbage' }),
    ).expect(400);
    expect(bad.body.code).toBe('INVALID_CURSOR');
  });
});
