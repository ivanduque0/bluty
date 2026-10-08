import { Injectable } from '@nestjs/common';
import { PrismaContractRepository } from '../../contracts/infrastructure/prisma-contract.repository.js';
import { PrismaAuditTrail } from '../../shared/infrastructure/prisma-audit-trail.js';
import { PrismaService } from '../../shared/infrastructure/prisma/prisma.service.js';
import {
  UnitsUnitOfWork,
  type UnitsTransaction,
} from '../application/ports/units-unit-of-work.js';
import { PrismaUnitRepository } from './prisma-unit.repository.js';

/** Runs the work inside a database transaction, with every repository bound to it. */
@Injectable()
export class PrismaUnitsUnitOfWork extends UnitsUnitOfWork {
  constructor(private readonly prisma: PrismaService) {
    super();
  }

  run<T>(work: (tx: UnitsTransaction) => Promise<T>): Promise<T> {
    return this.prisma.$transaction((db) =>
      work({
        contracts: new PrismaContractRepository(db),
        units: new PrismaUnitRepository(db),
        audit: new PrismaAuditTrail(db),
      }),
    );
  }
}
