import { Injectable } from '@nestjs/common';
import { PrismaAuditTrail } from '../../shared/infrastructure/prisma-audit-trail.js';
import { PrismaService } from '../../shared/infrastructure/prisma/prisma.service.js';
import {
  ContractsUnitOfWork,
  type ContractsTransaction,
} from '../application/ports/contracts-unit-of-work.js';
import { PrismaContractRepository } from './prisma-contract.repository.js';

/** Runs the work inside a database transaction, with every repository bound to it. */
@Injectable()
export class PrismaContractsUnitOfWork extends ContractsUnitOfWork {
  constructor(private readonly prisma: PrismaService) {
    super();
  }

  run<T>(work: (tx: ContractsTransaction) => Promise<T>): Promise<T> {
    return this.prisma.$transaction((db) =>
      work({
        contracts: new PrismaContractRepository(db),
        audit: new PrismaAuditTrail(db),
      }),
    );
  }
}
