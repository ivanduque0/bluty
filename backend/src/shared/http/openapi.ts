import type { INestApplication } from '@nestjs/common';
import {
  DocumentBuilder,
  SwaggerModule,
  type OpenAPIObject,
} from '@nestjs/swagger';
import { apiReference } from '@scalar/nestjs-api-reference';
import type { Request, Response } from 'express';

/** Name of the security scheme for CMS access tokens, used by @ApiBearerAuth. */
export const CMS_BEARER_AUTH = 'cms';

/** Name of the security scheme for app access tokens. */
export const APP_BEARER_AUTH = 'app';

/** Builds the OpenAPI document from the controllers and DTOs (enriched by the @nestjs/swagger CLI plugin). */
export function buildOpenApiDocument(app: INestApplication): OpenAPIObject {
  const config = new DocumentBuilder()
    .setTitle('Bluty API')
    .setDescription(
      'Access control platform: CMS administration, mobile app and gate controllers. ' +
        'Design and decisions: docs/architecture.md and docs/adr/ in the repository.',
    )
    .setVersion('0.1.0')
    .addBearerAuth(
      {
        type: 'http',
        scheme: 'bearer',
        bearerFormat: 'JWT',
        description: 'CMS access token from POST /cms/auth/login (15 minutes).',
      },
      CMS_BEARER_AUTH,
    )
    .addBearerAuth(
      {
        type: 'http',
        scheme: 'bearer',
        bearerFormat: 'JWT',
        description: 'App access token from POST /app/auth/login (15 minutes).',
      },
      APP_BEARER_AUTH,
    )
    .build();

  return SwaggerModule.createDocument(app, config, {
    // "AppAuth_login" instead of "AppAuthController_login": still unique, and the
    // generated mobile client reads as appAuthLogin().
    operationIdFactory: (controllerKey: string, methodKey: string) =>
      `${controllerKey.replace(/Controller$/, '')}_${methodKey}`,
  });
}

/** Serves the spec at /openapi.json and an interactive reference (Scalar) at /docs. */
export function setupApiDocs(app: INestApplication): void {
  const document = buildOpenApiDocument(app);

  app.use('/openapi.json', (_req: Request, res: Response) => {
    res.json(document);
  });
  app.use(
    '/docs',
    apiReference({
      pageTitle: 'Bluty API',
      url: '/openapi.json',
      theme: 'purple',
      persistAuth: true,
    }),
  );
}
