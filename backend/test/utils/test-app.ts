import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { AppModule } from '../../src/app.module.js';
import { configureApp } from '../../src/app.setup.js';
import { PasswordHasher } from '../../src/cms-auth/application/ports/password-hasher.js';
import type { CmsRole } from '../../src/cms-auth/domain/cms-role.js';
import { PrismaService } from '../../src/shared/infrastructure/prisma/prisma.service.js';

export interface TestContext {
  app: INestApplication;
  prisma: PrismaService;
}

export async function createTestApp(): Promise<TestContext> {
  const moduleRef = await Test.createTestingModule({
    imports: [AppModule],
  }).compile();
  const app = configureApp(moduleRef.createNestApplication());
  await app.init();
  return { app, prisma: app.get(PrismaService) };
}

/** Empties every table except Prisma's migration history. */
export async function resetDatabase(prisma: PrismaService): Promise<void> {
  const tables = await prisma.$queryRaw<{ tablename: string }[]>`
    SELECT tablename FROM pg_tables
    WHERE schemaname = 'public' AND tablename <> '_prisma_migrations'`;
  if (tables.length === 0) return;

  const list = tables.map(({ tablename }) => `"${tablename}"`).join(', ');
  await prisma.$executeRawUnsafe(`TRUNCATE ${list} RESTART IDENTITY CASCADE`);
}

export interface SeededCmsUser {
  id: string;
  email: string;
  password: string;
}

export async function seedCmsUser(
  ctx: TestContext,
  role: CmsRole,
  email = `${role}@bluty.test`,
): Promise<SeededCmsUser> {
  const password = 'a-long-test-password';
  const user = await ctx.prisma.cmsUser.create({
    data: {
      email,
      fullName: `Test ${role}`,
      role,
      passwordHash: await ctx.app.get(PasswordHasher).hash(password),
    },
  });
  return { id: user.id, email, password };
}

export interface LoginResponse {
  accessToken: string;
  refreshToken: string;
  expiresIn: number;
}

export async function loginAs(
  ctx: TestContext,
  user: SeededCmsUser,
): Promise<LoginResponse> {
  const response = await request(ctx.app.getHttpServer())
    .post('/cms/auth/login')
    .send({ email: user.email, password: user.password })
    .expect(200);
  return response.body as LoginResponse;
}
