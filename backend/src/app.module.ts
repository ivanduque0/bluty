import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { ThrottlerModule } from '@nestjs/throttler';
import { AccessEventsModule } from './access-events/access-events.module.js';
import { AppAuthModule } from './app-auth/app-auth.module.js';
import { AppSyncModule } from './app-sync/app-sync.module.js';
import { CmsAuthModule } from './cms-auth/cms-auth.module.js';
import { CmsUsersModule } from './cms-users/cms-users.module.js';
import { ContractsModule } from './contracts/contracts.module.js';
import { DevicesModule } from './devices/devices.module.js';
import { GatesModule } from './gates/gates.module.js';
import { MembershipsModule } from './memberships/memberships.module.js';
import { RemoteOpeningModule } from './remote-opening/remote-opening.module.js';
import { RestrictionsModule } from './restrictions/restrictions.module.js';
import { byClientIp } from './cms-auth/http/cms-rate-limits.js';
import { validateEnv } from './shared/config/env.validation.js';
import { HealthController } from './health/health.controller.js';
import { MqttModule } from './shared/infrastructure/mqtt/mqtt.module.js';
import { PrismaModule } from './shared/infrastructure/prisma/prisma.module.js';
import { SharedModule } from './shared/shared.module.js';
import { UnitsModule } from './units/units.module.js';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true, validate: validateEnv }),
    // Default limits; sensitive endpoints override them with @Throttle. "clientIp" is a
    // ceiling per browser IP, high enough to be inert except where an endpoint lowers it.
    ThrottlerModule.forRoot([
      { name: 'default', ttl: 60_000, limit: 100 },
      { name: 'clientIp', ttl: 60_000, limit: 1000, getTracker: byClientIp },
    ]),
    PrismaModule,
    MqttModule,
    SharedModule,
    CmsAuthModule,
    CmsUsersModule,
    ContractsModule,
    UnitsModule,
    GatesModule,
    MembershipsModule,
    RestrictionsModule,
    DevicesModule,
    AppAuthModule,
    AppSyncModule,
    AccessEventsModule,
    RemoteOpeningModule,
  ],
  controllers: [HealthController],
})
export class AppModule {}
