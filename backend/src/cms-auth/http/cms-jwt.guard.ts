import {
  CanActivate,
  ExecutionContext,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import {
  AccessTokenIssuer,
  type CmsPrincipal,
} from '../application/ports/access-token-issuer.js';

export interface RequestWithCmsPrincipal {
  headers: Record<string, string | string[] | undefined>;
  cmsPrincipal?: CmsPrincipal;
}

/** Requires a valid CMS access token (Bearer). Tokens issued for the app are rejected. */
@Injectable()
export class CmsJwtGuard implements CanActivate {
  constructor(private readonly accessTokens: AccessTokenIssuer) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context
      .switchToHttp()
      .getRequest<RequestWithCmsPrincipal>();
    const token = extractBearerToken(request.headers.authorization);
    const principal = token ? await this.accessTokens.verify(token) : null;
    if (!principal) throw new UnauthorizedException();

    request.cmsPrincipal = principal;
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
