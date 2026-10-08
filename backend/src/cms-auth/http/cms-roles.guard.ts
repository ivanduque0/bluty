import {
  CanActivate,
  ExecutionContext,
  ForbiddenException,
  Injectable,
  SetMetadata,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import type { CmsRole } from '../domain/cms-role.js';
import type { RequestWithCmsPrincipal } from './cms-jwt.guard.js';

const CMS_ROLES_KEY = 'cmsRoles';

/** Restricts a CMS endpoint to the given roles. Without it, any authenticated CMS user is allowed. */
export const CmsRoles = (...roles: CmsRole[]) =>
  SetMetadata(CMS_ROLES_KEY, roles);

/**
 * Single place where CMS permissions are checked (docs/architecture.md, section 7).
 * Must run after CmsJwtGuard.
 */
@Injectable()
export class CmsRolesGuard implements CanActivate {
  constructor(private readonly reflector: Reflector) {}

  canActivate(context: ExecutionContext): boolean {
    const required = this.reflector.getAllAndOverride<CmsRole[] | undefined>(
      CMS_ROLES_KEY,
      [context.getHandler(), context.getClass()],
    );
    if (!required || required.length === 0) return true;

    const principal = context
      .switchToHttp()
      .getRequest<RequestWithCmsPrincipal>().cmsPrincipal;
    if (principal && required.includes(principal.role)) return true;

    throw new ForbiddenException();
  }
}
