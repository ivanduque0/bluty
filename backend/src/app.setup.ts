import { INestApplication, ValidationPipe } from '@nestjs/common';

/** Global HTTP configuration, shared by main.ts and the end-to-end tests. */
export function configureApp(app: INestApplication): INestApplication {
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
