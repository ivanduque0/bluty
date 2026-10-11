import { Injectable } from '@nestjs/common';
import { PrismaAuditTrail } from '../../shared/infrastructure/prisma-audit-trail.js';
import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import { PrismaService } from '../../shared/infrastructure/prisma/prisma.service.js';
import {
  AppAuthUnitOfWork,
  AppUserLock,
  type AppAuthTransaction,
} from '../application/ports/app-auth-unit-of-work.js';
import { PrismaAppRefreshTokenRepository } from './prisma-app-refresh-token.repository.js';
import { PrismaUserDeviceRepository } from './prisma-user-device.repository.js';

/** Row lock on the user (SELECT … FOR UPDATE) until the transaction ends. */
class PrismaAppUserLock extends AppUserLock {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async lock(userId: string): Promise<void> {
    await this.db
      .$queryRaw`SELECT id FROM "app_user" WHERE id = ${userId}::uuid FOR UPDATE`;
  }
}

/** Runs the work inside a database transaction, with every repository bound to it. */
@Injectable()
export class PrismaAppAuthUnitOfWork extends AppAuthUnitOfWork {
  constructor(private readonly prisma: PrismaService) {
    super();
  }

  run<T>(work: (tx: AppAuthTransaction) => Promise<T>): Promise<T> {
    return this.prisma.$transaction((db) =>
      work({
        userLock: new PrismaAppUserLock(db),
        devices: new PrismaUserDeviceRepository(db),
        refreshTokens: new PrismaAppRefreshTokenRepository(db),
        audit: new PrismaAuditTrail(db),
      }),
    );
  }
}
