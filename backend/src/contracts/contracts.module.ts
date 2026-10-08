import { Module } from '@nestjs/common';
import { CmsAuthModule } from '../cms-auth/cms-auth.module.js';
import { PrismaService } from '../shared/infrastructure/prisma/prisma.service.js';
import { ContractRepository } from './application/ports/contract.repository.js';
import { ContractsUnitOfWork } from './application/ports/contracts-unit-of-work.js';
import {
  CreateContractUseCase,
  DeleteContractUseCase,
  GetContractUseCase,
  ListContractsUseCase,
  UpdateContractUseCase,
} from './application/use-cases/contract.use-cases.js';
import { ContractsController } from './http/contracts.controller.js';
import { PrismaContractRepository } from './infrastructure/prisma-contract.repository.js';
import { PrismaContractsUnitOfWork } from './infrastructure/prisma-contracts-unit-of-work.js';

/**
 * Contracts (customer sites) and their member limits, managed from the CMS.
 * Exports ContractRepository so units and gates can check their contract is active.
 */
@Module({
  imports: [CmsAuthModule],
  controllers: [ContractsController],
  providers: [
    // Ports → adapters
    { provide: ContractsUnitOfWork, useClass: PrismaContractsUnitOfWork },
    {
      provide: ContractRepository,
      useFactory: (prisma: PrismaService) =>
        new PrismaContractRepository(prisma),
      inject: [PrismaService],
    },
    // Application
    CreateContractUseCase,
    ListContractsUseCase,
    GetContractUseCase,
    UpdateContractUseCase,
    DeleteContractUseCase,
  ],
  exports: [ContractRepository],
})
export class ContractsModule {}
