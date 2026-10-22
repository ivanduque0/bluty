import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtModule } from '@nestjs/jwt';
import type { EnvironmentVariables } from '../shared/config/env.validation.js';
import { PrismaService } from '../shared/infrastructure/prisma/prisma.service.js';
import { AccessTokenIssuer } from './application/ports/access-token-issuer.js';
import { CmsAccountRepository } from './application/ports/cms-account.repository.js';
import { CMS_SESSION_SETTINGS } from './application/ports/cms-session-settings.js';
import { PasswordHasher } from './application/ports/password-hasher.js';
import { RefreshTokenUnitOfWork } from './application/ports/refresh-token-unit-of-work.js';
import { RefreshTokenRepository } from './application/ports/refresh-token.repository.js';
import { SessionIssuer } from './application/session-issuer.js';
import { GetCurrentAccountUseCase } from './application/use-cases/get-current-account.use-case.js';
import { LoginUseCase } from './application/use-cases/login.use-case.js';
import { LogoutUseCase } from './application/use-cases/logout.use-case.js';
import { RefreshSessionUseCase } from './application/use-cases/refresh-session.use-case.js';
import { CmsAuthController } from './http/cms-auth.controller.js';
import { CmsJwtGuard } from './http/cms-jwt.guard.js';
import { CmsRolesGuard } from './http/cms-roles.guard.js';
import { Argon2PasswordHasher } from './infrastructure/argon2-password-hasher.js';
import { JwtAccessTokenIssuer } from './infrastructure/jwt-access-token-issuer.js';
import { PrismaCmsAccountRepository } from './infrastructure/prisma-cms-account.repository.js';
import { PrismaRefreshTokenUnitOfWork } from './infrastructure/prisma-refresh-token-unit-of-work.js';
import { PrismaRefreshTokenRepository } from './infrastructure/prisma-refresh-token.repository.js';

/**
 * CMS authentication: login, sessions (refresh token rotation), guards and roles.
 * Exports what other CMS features need: guards, the token issuer and password hashing.
 */
@Module({
  // Secrets are passed per call (CMS and app tokens use different secrets).
  imports: [JwtModule.register({})],
  controllers: [CmsAuthController],
  providers: [
    // Ports → adapters
    { provide: PasswordHasher, useClass: Argon2PasswordHasher },
    { provide: AccessTokenIssuer, useClass: JwtAccessTokenIssuer },
    { provide: RefreshTokenUnitOfWork, useClass: PrismaRefreshTokenUnitOfWork },
    {
      provide: CmsAccountRepository,
      useFactory: (prisma: PrismaService) =>
        new PrismaCmsAccountRepository(prisma),
      inject: [PrismaService],
    },
    {
      provide: RefreshTokenRepository,
      useFactory: (prisma: PrismaService) =>
        new PrismaRefreshTokenRepository(prisma),
      inject: [PrismaService],
    },
    {
      provide: CMS_SESSION_SETTINGS,
      useFactory: (config: ConfigService<EnvironmentVariables, true>) => ({
        refreshTokenTtlDays: config.get('CMS_REFRESH_TOKEN_TTL_DAYS', {
          infer: true,
        }),
      }),
      inject: [ConfigService],
    },
    // Application
    SessionIssuer,
    LoginUseCase,
    RefreshSessionUseCase,
    LogoutUseCase,
    GetCurrentAccountUseCase,
    // HTTP
    CmsJwtGuard,
    CmsRolesGuard,
  ],
  exports: [
    AccessTokenIssuer,
    PasswordHasher,
    CmsJwtGuard,
    CmsRolesGuard,
    // For cms-users: changing your password starts a fresh session.
    SessionIssuer,
    RefreshTokenRepository,
    // For devices: reading provisioning data confirms the caller's password.
    CmsAccountRepository,
  ],
})
export class CmsAuthModule {}
