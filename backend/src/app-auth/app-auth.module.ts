import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtModule } from '@nestjs/jwt';
import { CmsAuthModule } from '../cms-auth/cms-auth.module.js';
import type { EnvironmentVariables } from '../shared/config/env.validation.js';
import { PrismaService } from '../shared/infrastructure/prisma/prisma.service.js';
import { AppSessionIssuer } from './application/app-session-issuer.js';
import { AppAccessTokenIssuer } from './application/ports/app-access-token-issuer.js';
import { AppAccountRepository } from './application/ports/app-account.repository.js';
import { AppAuthUnitOfWork } from './application/ports/app-auth-unit-of-work.js';
import { AppRefreshTokenRepository } from './application/ports/app-refresh-token.repository.js';
import { APP_SESSION_SETTINGS } from './application/ports/app-session-settings.js';
import { UserDeviceRepository } from './application/ports/user-device.repository.js';
import { AppLoginUseCase } from './application/use-cases/app-login.use-case.js';
import { AppLogoutUseCase } from './application/use-cases/app-logout.use-case.js';
import { GetAppProfileUseCase } from './application/use-cases/get-app-profile.use-case.js';
import { RefreshAppSessionUseCase } from './application/use-cases/refresh-app-session.use-case.js';
import {
  ListUserDevicesUseCase,
  ReleaseUserDeviceUseCase,
} from './application/use-cases/user-device.use-cases.js';
import { AppAuthController } from './http/app-auth.controller.js';
import { AppJwtGuard } from './http/app-jwt.guard.js';
import { AppUserDevicesController } from './http/app-user-devices.controller.js';
import { AppUserThrottlerGuard } from './http/app-user-throttler.guard.js';
import { JwtAppAccessTokenIssuer } from './infrastructure/jwt-app-access-token-issuer.js';
import { PrismaAppAccountRepository } from './infrastructure/prisma-app-account.repository.js';
import { PrismaAppAuthUnitOfWork } from './infrastructure/prisma-app-auth-unit-of-work.js';
import { PrismaAppRefreshTokenRepository } from './infrastructure/prisma-app-refresh-token.repository.js';
import { PrismaUserDeviceRepository } from './infrastructure/prisma-user-device.repository.js';

/**
 * Mobile app authentication (ADR-0007): phone + device login, sessions bound to the device,
 * and device release from the CMS. Exports the guard for app endpoints.
 */
@Module({
  // Secrets are passed per call (CMS and app tokens use different secrets).
  imports: [JwtModule.register({}), CmsAuthModule],
  controllers: [AppAuthController, AppUserDevicesController],
  providers: [
    // Ports → adapters
    { provide: AppAccessTokenIssuer, useClass: JwtAppAccessTokenIssuer },
    { provide: AppAuthUnitOfWork, useClass: PrismaAppAuthUnitOfWork },
    {
      provide: AppAccountRepository,
      useFactory: (prisma: PrismaService) =>
        new PrismaAppAccountRepository(prisma),
      inject: [PrismaService],
    },
    {
      provide: UserDeviceRepository,
      useFactory: (prisma: PrismaService) =>
        new PrismaUserDeviceRepository(prisma),
      inject: [PrismaService],
    },
    {
      provide: AppRefreshTokenRepository,
      useFactory: (prisma: PrismaService) =>
        new PrismaAppRefreshTokenRepository(prisma),
      inject: [PrismaService],
    },
    {
      provide: APP_SESSION_SETTINGS,
      useFactory: (config: ConfigService<EnvironmentVariables, true>) => ({
        refreshTokenTtlDays: config.get('APP_REFRESH_TOKEN_TTL_DAYS', {
          infer: true,
        }),
      }),
      inject: [ConfigService],
    },
    // Application
    AppSessionIssuer,
    AppLoginUseCase,
    RefreshAppSessionUseCase,
    AppLogoutUseCase,
    GetAppProfileUseCase,
    ListUserDevicesUseCase,
    ReleaseUserDeviceUseCase,
    // HTTP
    AppJwtGuard,
    AppUserThrottlerGuard,
  ],
  exports: [
    AppJwtGuard,
    AppUserThrottlerGuard,
    AppAccessTokenIssuer,
    UserDeviceRepository,
  ],
})
export class AppAuthModule {}
