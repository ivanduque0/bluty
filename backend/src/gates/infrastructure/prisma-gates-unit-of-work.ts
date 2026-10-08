import { Injectable } from '@nestjs/common';
import { PrismaContractRepository } from '../../contracts/infrastructure/prisma-contract.repository.js';
import { PrismaAuditTrail } from '../../shared/infrastructure/prisma-audit-trail.js';
import { PrismaService } from '../../shared/infrastructure/prisma/prisma.service.js';
import {
  GatesUnitOfWork,
  type GatesTransaction,
} from '../application/ports/gates-unit-of-work.js';
import { PrismaGateRepository } from './prisma-gate.repository.js';

/** Runs the work inside a database transaction, with every repository bound to it. */
@Injectable()
export class PrismaGatesUnitOfWork extends GatesUnitOfWork {
  constructor(private readonly prisma: PrismaService) {
    super();
  }

  run<T>(work: (tx: GatesTransaction) => Promise<T>): Promise<T> {
    return this.prisma.$transaction((db) =>
      work({
        contracts: new PrismaContractRepository(db),
        gates: new PrismaGateRepository(db),
        audit: new PrismaAuditTrail(db),
      }),
    );
  }
}
