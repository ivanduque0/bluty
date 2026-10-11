import { createParamDecorator, ExecutionContext } from '@nestjs/common';
import type { AppPrincipal } from '../application/ports/app-access-token-issuer.js';
import type { RequestWithAppPrincipal } from './app-jwt.guard.js';

/** Injects the app user and device authenticated by AppJwtGuard. */
export const CurrentAppPrincipal = createParamDecorator(
  (_data: unknown, context: ExecutionContext): AppPrincipal | undefined =>
    context.switchToHttp().getRequest<RequestWithAppPrincipal>().appPrincipal,
);
