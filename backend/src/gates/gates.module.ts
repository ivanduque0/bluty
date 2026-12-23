import { Module } from '@nestjs/common';
import { CmsAuthModule } from '../cms-auth/cms-auth.module.js';
import { ContractsModule } from '../contracts/contracts.module.js';
import { PrismaService } from '../shared/infrastructure/prisma/prisma.service.js';
import { GateRepository } from './application/ports/gate.repository.js';
import { GatesUnitOfWork } from './application/ports/gates-unit-of-work.js';
import {
  CreateGateUseCase,
  DeleteGateUseCase,
  ListGatesUseCase,
  UpdateGateUseCase,
} from './application/use-cases/gate.use-cases.js';
import { GatesController } from './http/gates.controller.js';
import { PrismaGateRepository } from './infrastructure/prisma-gate.repository.js';
import { PrismaGatesUnitOfWork } from './infrastructure/prisma-gates-unit-of-work.js';

/** Gates of a contract, managed from the CMS. Depends on contracts and cms-auth. */
@Module({
  imports: [CmsAuthModule, ContractsModule],
  controllers: [GatesController],
  providers: [
    // Ports → adapters
    { provide: GatesUnitOfWork, useClass: PrismaGatesUnitOfWork },
    {
      provide: GateRepository,
      useFactory: (prisma: PrismaService) => new PrismaGateRepository(prisma),
      inject: [PrismaService],
    },
    // Application
    CreateGateUseCase,
    ListGatesUseCase,
    UpdateGateUseCase,
    DeleteGateUseCase,
  ],
  exports: [GateRepository],
})
export class GatesModule {}
