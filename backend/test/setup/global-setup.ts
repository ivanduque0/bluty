import { execSync } from 'node:child_process';

/**
 * Runs once before the e2e suite: refuses to touch a non-test database, then applies
 * all migrations so the schema (including hand-written constraints) matches production.
 */
export default function setup(): void {
  const url = process.env.DATABASE_URL;
  if (!url) throw new Error('DATABASE_URL is not set for e2e tests');

  const databaseName = new URL(url).pathname.slice(1);
  if (!databaseName.endsWith('_test')) {
    throw new Error(
      `Refusing to run e2e tests against "${databaseName}": the database name must end in "_test".`,
    );
  }

  execSync('npx prisma migrate deploy', { stdio: 'inherit' });
}
