import { writeFile } from 'node:fs/promises';
import { resolve } from 'node:path';
import { NestFactory } from '@nestjs/core';
import { AppModule } from '../../app.module.js';
import { buildOpenApiDocument } from './openapi.js';

/**
 * Writes openapi.json at the backend root. CI regenerates it and fails if it differs,
 * so the committed spec always matches the code (the CMS and app clients are generated from it).
 *   npm run openapi:generate
 */
async function main(): Promise<void> {
  const app = await NestFactory.create(AppModule, { logger: ['error'] });
  try {
    const document = buildOpenApiDocument(app);
    const path = resolve('openapi.json');
    await writeFile(path, `${JSON.stringify(document, null, 2)}\n`);
    console.log(`OpenAPI spec written to ${path}`);
  } finally {
    await app.close();
  }
}

main().catch((error: unknown) => {
  console.error(error instanceof Error ? error.message : error);
  process.exit(1);
});
