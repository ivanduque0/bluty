import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import { TOKEN_ISSUER } from '../../cms-auth/infrastructure/jwt-access-token-issuer.js';
import type { EnvironmentVariables } from '../../shared/config/env.validation.js';
import {
  AppAccessTokenIssuer,
  type AppPrincipal,
  type IssuedAppAccessToken,
} from '../application/ports/app-access-token-issuer.js';

/** Audience for app tokens. CMS tokens use another audience and secret, so neither works for the other. */
export const APP_TOKEN_AUDIENCE = 'bluty-app';

interface AppAccessTokenPayload {
  sub: string;
  /** user_device id: the session is bound to this phone. */
  did: string;
}

/** HS256 JWTs signed with APP_JWT_SECRET. */
@Injectable()
export class JwtAppAccessTokenIssuer extends AppAccessTokenIssuer {
  constructor(
    private readonly jwt: JwtService,
    private readonly config: ConfigService<EnvironmentVariables, true>,
  ) {
    super();
  }

  async issue(principal: AppPrincipal): Promise<IssuedAppAccessToken> {
    const expiresIn = this.config.get('APP_ACCESS_TOKEN_TTL_SECONDS', {
      infer: true,
    });
    const payload: AppAccessTokenPayload = {
      sub: principal.userId,
      did: principal.deviceId,
    };
    const token = await this.jwt.signAsync(payload, {
      secret: this.secret,
      audience: APP_TOKEN_AUDIENCE,
      issuer: TOKEN_ISSUER,
      algorithm: 'HS256',
      expiresIn,
    });
    return { token, expiresIn };
  }

  async verify(token: string): Promise<AppPrincipal | null> {
    try {
      const payload = await this.jwt.verifyAsync<AppAccessTokenPayload>(token, {
        secret: this.secret,
        audience: APP_TOKEN_AUDIENCE,
        issuer: TOKEN_ISSUER,
        algorithms: ['HS256'],
      });
      if (typeof payload.sub !== 'string' || typeof payload.did !== 'string') {
        return null;
      }
      return { userId: payload.sub, deviceId: payload.did };
    } catch {
      return null;
    }
  }

  private get secret(): string {
    return this.config.get('APP_JWT_SECRET', { infer: true });
  }
}
