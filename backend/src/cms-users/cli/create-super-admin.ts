import { randomBytes } from 'node:crypto';
import { parseArgs } from 'node:util';
import { NestFactory } from '@nestjs/core';
import { AppModule } from '../../app.module.js';
import { CreateSuperAdminUseCase } from '../application/use-cases/create-super-admin.use-case.js';

/**
 * Creates a super admin so the CMS can be accessed for the first time.
 *   npm run cms:create-super-admin -- --email admin@example.com --name "Jane Doe"
 * A random password is generated and printed once. `--password` sets one instead (12+
 * characters), e.g. for the CMS end-to-end tests; it isn't printed.
 */
async function main(): Promise<void> {
  const { values } = parseArgs({
    options: {
      email: { type: 'string' },
      name: { type: 'string' },
      password: { type: 'string' },
    },
  });
  if (!values.email || !values.name) {
    throw new Error(
      'Usage: --email <email> --name "<full name>" [--password <12+ characters>]',
    );
  }
  if (values.password !== undefined && values.password.length < 12) {
    throw new Error('The password must have at least 12 characters');
  }

  const app = await NestFactory.createApplicationContext(AppModule, {
    logger: ['error'],
  });
  try {
    const password = values.password ?? randomBytes(18).toString('base64url');
    const user = await app.get(CreateSuperAdminUseCase).execute({
      email: values.email,
      fullName: values.name,
      password,
    });

    console.log(`Super admin created: ${user.email}`);
    // A password given on the command line is already known: don't echo it.
    if (!values.password) {
      console.log(`Password (shown only once): ${password}`);
    }
  } finally {
    await app.close();
  }
}

main().catch((error: unknown) => {
  console.error(error instanceof Error ? error.message : error);
  process.exit(1);
});
