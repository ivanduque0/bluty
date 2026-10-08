import { ConfigService } from '@nestjs/config';
import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module.js';
import { configureApp } from './app.setup.js';
import { setupApiDocs } from './shared/http/openapi.js';
import type { EnvironmentVariables } from './shared/config/env.validation.js';

async function bootstrap() {
  const app = configureApp(await NestFactory.create(AppModule));
  const config = app.get(ConfigService<EnvironmentVariables, true>);
  const docsEnabled =
    config.get('API_DOCS_ENABLED', { infer: true }) ??
    config.get('NODE_ENV', { infer: true }) !== 'production';
  if (docsEnabled) setupApiDocs(app);
  await app.listen(config.get('PORT', { infer: true }));
}
await bootstrap();
