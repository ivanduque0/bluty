import { Injectable } from '@nestjs/common';
import { PrismaRefreshTokenRepository } from '../../cms-auth/infrastructure/prisma-refresh-token.repository.js';
import { PrismaService } from '../../shared/infrastructure/prisma/prisma.service.js';
import { PrismaAuditTrail } from '../../shared/infrastructure/prisma-audit-trail.js';
import {
  CmsUsersUnitOfWork,
  type CmsUsersTransaction,
} from '../application/ports/cms-users-unit-of-work.js';
import { PrismaCmsUserRepository } from './prisma-cms-user.repository.js';

/** Runs the work inside a database transaction, with every repository bound to it. */
@Injectable()
export class PrismaCmsUsersUnitOfWork extends CmsUsersUnitOfWork {
  constructor(private readonly prisma: PrismaService) {
    super();
  }

  run<T>(work: (tx: CmsUsersTransaction) => Promise<T>): Promise<T> {
    return this.prisma.$transaction((db) =>
      work({
        users: new PrismaCmsUserRepository(db),
        sessions: new PrismaRefreshTokenRepository(db),
        audit: new PrismaAuditTrail(db),
      }),
    );
  }
}
