import { Injectable } from '@nestjs/common';
import { ThrottlerGuard } from '@nestjs/throttler';
import type { RequestWithAppPrincipal } from './app-jwt.guard.js';

/**
 * Rate limits per app user instead of per IP (many phones share an IP behind mobile
 * carriers). Use after AppJwtGuard, which sets the user.
 */
@Injectable()
export class AppUserThrottlerGuard extends ThrottlerGuard {
  protected override getTracker(
    request: RequestWithAppPrincipal & { ip?: string },
  ): Promise<string> {
    return Promise.resolve(
      request.appPrincipal
        ? `app-user:${request.appPrincipal.userId}`
        : (request.ip ?? ''),
    );
  }
}
