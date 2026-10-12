import { INestApplication, ValidationPipe } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { EnvironmentVariables } from './shared/config/env.validation.js';
import { clientIpMiddleware } from './shared/http/client-ip.js';

/** Global HTTP configuration, shared by main.ts and the end-to-end tests. */
export function configureApp(app: INestApplication): INestApplication {
  // Before the rate limits read it: which browser a request really comes from.
  const config = app.get(ConfigService<EnvironmentVariables, true>);
  app.use(clientIpMiddleware(config.get('CMS_PROXY_SECRET', { infer: true })));
  app.useGlobalPipes(
    new ValidationPipe({
      // Strip unknown properties and reject requests that send them.
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
    }),
  );
  app.enableShutdownHooks();
  return app;
}
