import { Logger, Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { AccessEventsModule } from '../access-events/access-events.module.js';
import { AppAuthModule } from '../app-auth/app-auth.module.js';
import { RestrictionsModule } from '../restrictions/restrictions.module.js';
import type { EnvironmentVariables } from '../shared/config/env.validation.js';
import { PrismaService } from '../shared/infrastructure/prisma/prisma.service.js';
import { OpeningCommands } from './application/ports/opening-commands.js';
import { PendingOpenings } from './application/ports/pending-openings.js';
import { RemoteOpeningReadModel } from './application/ports/remote-opening-read-model.js';
import { ApplyRemoteReportUseCase } from './application/use-cases/apply-remote-report.use-case.js';
import {
  DEFAULT_REMOTE_OPENING_TIMEOUT_MS,
  OpenGateUseCase,
  REMOTE_OPENING_TIMEOUT_MS,
} from './application/use-cases/open-gate.use-case.js';
import { AppGatesController } from './http/app-gates.controller.js';
import { InMemoryPendingOpenings } from './infrastructure/in-memory-pending-openings.js';
import { MqttOpeningCommands } from './infrastructure/mqtt-opening-commands.js';
import { PrismaRemoteOpeningReadModel } from './infrastructure/prisma-remote-opening-read-model.js';
import { RedisPendingOpenings } from './infrastructure/redis-pending-openings.js';
import { RemoteReportsListener } from './infrastructure/remote-reports.listener.js';

/** Through Redis when it's configured; in memory otherwise, which needs a single instance. */
export function pendingOpeningsFor(
  redisUrl: string | undefined,
): PendingOpenings {
  if (redisUrl) return new RedisPendingOpenings(redisUrl);
  new Logger(RemoteOpeningModule.name).log(
    'REDIS_URL is not set: remote openings wait in memory (one API instance only)',
  );
  return new InMemoryPendingOpenings();
}

/**
 * Opening a gate over the internet, through its online controller (ADR-0002, ADR-0015): the
 * app's request waits for the controller's reply, and the backend records the attempt in
 * the access log.
 */
@Module({
  imports: [AccessEventsModule, RestrictionsModule, AppAuthModule],
  controllers: [AppGatesController],
  providers: [
    // Ports → adapters
    {
      provide: RemoteOpeningReadModel,
      useFactory: (prisma: PrismaService) =>
        new PrismaRemoteOpeningReadModel(prisma),
      inject: [PrismaService],
    },
    { provide: OpeningCommands, useClass: MqttOpeningCommands },
    {
      provide: REMOTE_OPENING_TIMEOUT_MS,
      useValue: DEFAULT_REMOTE_OPENING_TIMEOUT_MS,
    },
    {
      provide: PendingOpenings,
      inject: [ConfigService],
      useFactory: (config: ConfigService<EnvironmentVariables, true>) =>
        pendingOpeningsFor(config.get('REDIS_URL', { infer: true })),
    },
    // Application
    OpenGateUseCase,
    ApplyRemoteReportUseCase,
    // MQTT
    RemoteReportsListener,
  ],
  exports: [PendingOpenings],
})
export class RemoteOpeningModule {}
