import { ExecutionContext, ForbiddenException } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import type { CmsPrincipal } from '../application/ports/access-token-issuer.js';
import type { CmsRole } from '../domain/cms-role.js';
import { CmsRolesGuard } from './cms-roles.guard.js';

function contextFor(cmsPrincipal?: CmsPrincipal): ExecutionContext {
  return {
    getHandler: () => () => undefined,
    getClass: () => class {},
    switchToHttp: () => ({ getRequest: () => ({ cmsPrincipal }) }),
  } as unknown as ExecutionContext;
}

function guardRequiring(roles: CmsRole[] | undefined): CmsRolesGuard {
  const reflector = {
    getAllAndOverride: () => roles,
  } as unknown as Reflector;
  return new CmsRolesGuard(reflector);
}

const superAdmin: CmsPrincipal = { id: 'u1', role: 'super_admin' };
const staff: CmsPrincipal = { id: 'u2', role: 'staff' };
const technician: CmsPrincipal = { id: 'u3', role: 'technician' };

describe('CmsRolesGuard', () => {
  it.each([
    ['no roles', undefined],
    ['an empty list', []],
  ])('with %s, allows the roles that use the CMS only', (_case, roles) => {
    const guard = guardRequiring(roles);

    expect(guard.canActivate(contextFor(superAdmin))).toBe(true);
    expect(guard.canActivate(contextFor(staff))).toBe(true);
    // A route that forgets to name its roles stays closed to technicians.
    expect(() => guard.canActivate(contextFor(technician))).toThrow(
      ForbiddenException,
    );
  });

  it('allows a technician where the route names the role', () => {
    const guard = guardRequiring(['super_admin', 'technician']);

    expect(guard.canActivate(contextFor(technician))).toBe(true);
    expect(() => guard.canActivate(contextFor(staff))).toThrow(
      ForbiddenException,
    );
  });

  it('allows users with a required role', () => {
    const guard = guardRequiring(['super_admin']);

    expect(guard.canActivate(contextFor(superAdmin))).toBe(true);
  });

  it('forbids users without a required role', () => {
    const guard = guardRequiring(['super_admin']);

    expect(() => guard.canActivate(contextFor(staff))).toThrow(
      ForbiddenException,
    );
  });

  it('forbids when no user is attached to the request', () => {
    const guard = guardRequiring(['staff']);

    expect(() => guard.canActivate(contextFor(undefined))).toThrow(
      ForbiddenException,
    );
  });
});
