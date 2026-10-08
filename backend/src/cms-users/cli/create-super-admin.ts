import { randomBytes } from 'node:crypto';
import { parseArgs } from 'node:util';
import { NestFactory } from '@nestjs/core';
import { AppModule } from '../../app.module.js';
import { CreateSuperAdminUseCase } from '../application/use-cases/create-super-admin.use-case.js';

/**
 * Creates a super admin so the CMS can be accessed for the first time.
 *   npm run cms:create-super-admin -- --email admin@example.com --name "Jane Doe"
 * A random password is generated and printed once.
 */
async function main(): Promise<void> {
  const { values } = parseArgs({
    options: { email: { type: 'string' }, name: { type: 'string' } },
  });
  if (!values.email || !values.name) {
    throw new Error('Usage: --email <email> --name "<full name>"');
  }

  const app = await NestFactory.createApplicationContext(AppModule, {
    logger: ['error'],
  });
  try {
    const password = randomBytes(18).toString('base64url');
    const user = await app.get(CreateSuperAdminUseCase).execute({
      email: values.email,
      fullName: values.name,
      password,
    });

    console.log(`Super admin created: ${user.email}`);
    console.log(`Password (shown only once): ${password}`);
  } finally {
    await app.close();
  }
}

main().catch((error: unknown) => {
  console.error(error instanceof Error ? error.message : error);
  process.exit(1);
});
