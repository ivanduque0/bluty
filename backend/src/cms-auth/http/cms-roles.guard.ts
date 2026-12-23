import {
  CanActivate,
  ExecutionContext,
  ForbiddenException,
  Injectable,
  SetMetadata,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { CMS_PANEL_ROLES, type CmsRole } from '../domain/cms-role.js';
import type { RequestWithCmsPrincipal } from './cms-jwt.guard.js';

const CMS_ROLES_KEY = 'cmsRoles';

/** Restricts a CMS endpoint to the given roles. Without it, those that use the CMS (CMS_PANEL_ROLES). */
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
    const allowed = required?.length ? required : CMS_PANEL_ROLES;

    const principal = context
      .switchToHttp()
      .getRequest<RequestWithCmsPrincipal>().cmsPrincipal;
    if (principal && allowed.includes(principal.role)) return true;

    throw new ForbiddenException();
  }
}
