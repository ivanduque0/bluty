import {
  CanActivate,
  ExecutionContext,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import {
  AppAccessTokenIssuer,
  type AppPrincipal,
} from '../application/ports/app-access-token-issuer.js';
import { UserDeviceRepository } from '../application/ports/user-device.repository.js';

export interface RequestWithAppPrincipal {
  headers: Record<string, string | string[] | undefined>;
  appPrincipal?: AppPrincipal;
}

/**
 * Requires a valid app access token (Bearer) whose device is still bound. Checking the
 * device on every request means a release from the CMS takes effect immediately, not when
 * the 15-minute token expires. CMS tokens are rejected.
 */
@Injectable()
export class AppJwtGuard implements CanActivate {
  constructor(
    private readonly accessTokens: AppAccessTokenIssuer,
    private readonly devices: UserDeviceRepository,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context
      .switchToHttp()
      .getRequest<RequestWithAppPrincipal>();
    const token = extractBearerToken(request.headers.authorization);
    const principal = token ? await this.accessTokens.verify(token) : null;
    if (!principal) throw new UnauthorizedException();

    const device = await this.devices.findById(principal.deviceId);
    if (!device || device.releasedAt || device.userId !== principal.userId) {
      throw new UnauthorizedException();
    }

    request.appPrincipal = principal;
    return true;
  }
}

function extractBearerToken(
  header: string | string[] | undefined,
): string | undefined {
  if (typeof header !== 'string') return undefined;
  const [scheme, token] = header.split(' ');
  return scheme === 'Bearer' && token ? token : undefined;
}
