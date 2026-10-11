import { Injectable } from '@nestjs/common';
import { PrismaContractRepository } from '../../contracts/infrastructure/prisma-contract.repository.js';
import { PrismaGateRepository } from '../../gates/infrastructure/prisma-gate.repository.js';
import { PrismaMembershipRepository } from '../../memberships/infrastructure/prisma-membership.repository.js';
import { PrismaAuditTrail } from '../../shared/infrastructure/prisma-audit-trail.js';
import { PrismaService } from '../../shared/infrastructure/prisma/prisma.service.js';
import { PrismaUnitRepository } from '../../units/infrastructure/prisma-unit.repository.js';
import {
  RestrictionsUnitOfWork,
  type RestrictionsTransaction,
} from '../application/ports/restrictions-unit-of-work.js';
import { PrismaRestrictionRepository } from './prisma-restriction.repository.js';

/** Runs the work inside a database transaction, with every repository bound to it. */
@Injectable()
export class PrismaRestrictionsUnitOfWork extends RestrictionsUnitOfWork {
  constructor(private readonly prisma: PrismaService) {
    super();
  }

  run<T>(work: (tx: RestrictionsTransaction) => Promise<T>): Promise<T> {
    return this.prisma.$transaction((db) =>
      work({
        contracts: new PrismaContractRepository(db),
        units: new PrismaUnitRepository(db),
        gates: new PrismaGateRepository(db),
        memberships: new PrismaMembershipRepository(db),
        restrictions: new PrismaRestrictionRepository(db),
        audit: new PrismaAuditTrail(db),
      }),
    );
  }
}
