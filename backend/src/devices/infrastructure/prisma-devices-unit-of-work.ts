import { Injectable } from '@nestjs/common';
import { PrismaContractRepository } from '../../contracts/infrastructure/prisma-contract.repository.js';
import { PrismaGateRepository } from '../../gates/infrastructure/prisma-gate.repository.js';
import { PrismaAuditTrail } from '../../shared/infrastructure/prisma-audit-trail.js';
import type { PrismaExecutor } from '../../shared/infrastructure/prisma-executor.js';
import { PrismaService } from '../../shared/infrastructure/prisma/prisma.service.js';
import {
  ContractLock,
  DevicesUnitOfWork,
  type DevicesTransaction,
} from '../application/ports/devices-unit-of-work.js';
import { PrismaActuatorRepository } from './prisma-actuator.repository.js';
import { PrismaControllerDeviceRepository } from './prisma-controller-device.repository.js';
import { PrismaDeviceLinkRepository } from './prisma-device-link.repository.js';
import { PrismaDeviceNetworkRepository } from './prisma-device-network.repository.js';

/**
 * Row lock on the contract (SELECT … FOR UPDATE) until the transaction ends: other device
 * changes in the same contract wait, so IP checks and writes can't interleave.
 */
class PrismaContractLock extends ContractLock {
  constructor(private readonly db: PrismaExecutor) {
    super();
  }

  async lock(contractId: string): Promise<void> {
    await this.db
      .$queryRaw`SELECT id FROM "contract" WHERE id = ${contractId}::uuid FOR UPDATE`;
  }
}

/** Runs the work inside a database transaction, with every repository bound to it. */
@Injectable()
export class PrismaDevicesUnitOfWork extends DevicesUnitOfWork {
  constructor(private readonly prisma: PrismaService) {
    super();
  }

  run<T>(work: (tx: DevicesTransaction) => Promise<T>): Promise<T> {
    return this.prisma.$transaction((db) =>
      work({
        contracts: new PrismaContractRepository(db),
        contractLock: new PrismaContractLock(db),
        gates: new PrismaGateRepository(db),
        controllers: new PrismaControllerDeviceRepository(db),
        actuators: new PrismaActuatorRepository(db),
        links: new PrismaDeviceLinkRepository(db),
        networks: new PrismaDeviceNetworkRepository(db),
        audit: new PrismaAuditTrail(db),
      }),
    );
  }
}
