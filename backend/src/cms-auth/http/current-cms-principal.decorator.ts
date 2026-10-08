import { createParamDecorator, ExecutionContext } from '@nestjs/common';
import type { CmsPrincipal } from '../application/ports/access-token-issuer.js';
import type { RequestWithCmsPrincipal } from './cms-jwt.guard.js';

/** Injects the CMS user authenticated by CmsJwtGuard. */
export const CurrentCmsPrincipal = createParamDecorator(
  (_data: unknown, context: ExecutionContext): CmsPrincipal | undefined =>
    context.switchToHttp().getRequest<RequestWithCmsPrincipal>().cmsPrincipal,
);
