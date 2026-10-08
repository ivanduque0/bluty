import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import type { EnvironmentVariables } from '../../shared/config/env.validation.js';
import {
  AccessTokenIssuer,
  type CmsPrincipal,
  type IssuedAccessToken,
} from '../application/ports/access-token-issuer.js';
import { CMS_ROLES, type CmsRole } from '../domain/cms-role.js';

/** Audience and issuer for CMS tokens. App tokens use a different audience and secret. */
export const CMS_TOKEN_AUDIENCE = 'bluty-cms';
export const TOKEN_ISSUER = 'bluty-api';

interface CmsAccessTokenPayload {
  sub: string;
  role: CmsRole;
}

/** HS256 JWTs signed with CMS_JWT_SECRET. */
@Injectable()
export class JwtAccessTokenIssuer extends AccessTokenIssuer {
  constructor(
    private readonly jwt: JwtService,
    private readonly config: ConfigService<EnvironmentVariables, true>,
  ) {
    super();
  }

  async issue(principal: CmsPrincipal): Promise<IssuedAccessToken> {
    const expiresIn = this.config.get('CMS_ACCESS_TOKEN_TTL_SECONDS', {
      infer: true,
    });
    const payload: CmsAccessTokenPayload = {
      sub: principal.id,
      role: principal.role,
    };
    const token = await this.jwt.signAsync(payload, {
      secret: this.secret,
      audience: CMS_TOKEN_AUDIENCE,
      issuer: TOKEN_ISSUER,
      algorithm: 'HS256',
      expiresIn,
    });
    return { token, expiresIn };
  }

  async verify(token: string): Promise<CmsPrincipal | null> {
    try {
      const payload = await this.jwt.verifyAsync<CmsAccessTokenPayload>(token, {
        secret: this.secret,
        audience: CMS_TOKEN_AUDIENCE,
        issuer: TOKEN_ISSUER,
        algorithms: ['HS256'],
      });
      if (!CMS_ROLES.includes(payload.role)) return null;
      return { id: payload.sub, role: payload.role };
    } catch {
      return null;
    }
  }

  private get secret(): string {
    return this.config.get('CMS_JWT_SECRET', { infer: true });
  }
}
