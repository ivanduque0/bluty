import { Logger, Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { EnvironmentVariables } from '../shared/config/env.validation.js';
import { PendingOpenings } from './application/ports/pending-openings.js';
import { InMemoryPendingOpenings } from './infrastructure/in-memory-pending-openings.js';
import { RedisPendingOpenings } from './infrastructure/redis-pending-openings.js';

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

/** Opening a gate over the internet, through its online controller (ADR-0002). */
@Module({
  providers: [
    {
      provide: PendingOpenings,
      inject: [ConfigService],
      useFactory: (config: ConfigService<EnvironmentVariables, true>) =>
        pendingOpeningsFor(config.get('REDIS_URL', { infer: true })),
    },
  ],
  exports: [PendingOpenings],
})
export class RemoteOpeningModule {}
