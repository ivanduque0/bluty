import { Module } from '@nestjs/common';
import { CmsAuthModule } from '../cms-auth/cms-auth.module.js';
import { ContractsModule } from '../contracts/contracts.module.js';
import { PrismaService } from '../shared/infrastructure/prisma/prisma.service.js';
import { UnitRepository } from './application/ports/unit.repository.js';
import { UnitsUnitOfWork } from './application/ports/units-unit-of-work.js';
import {
  CreateUnitUseCase,
  DeleteUnitUseCase,
  ListUnitsUseCase,
  RenameUnitUseCase,
} from './application/use-cases/unit.use-cases.js';
import { UnitsController } from './http/units.controller.js';
import { PrismaUnitRepository } from './infrastructure/prisma-unit.repository.js';
import { PrismaUnitsUnitOfWork } from './infrastructure/prisma-units-unit-of-work.js';

/** Units of a contract, managed from the CMS. Depends on contracts and cms-auth. */
@Module({
  imports: [CmsAuthModule, ContractsModule],
  controllers: [UnitsController],
  providers: [
    // Ports → adapters
    { provide: UnitsUnitOfWork, useClass: PrismaUnitsUnitOfWork },
    {
      provide: UnitRepository,
      useFactory: (prisma: PrismaService) => new PrismaUnitRepository(prisma),
      inject: [PrismaService],
    },
    // Application
    CreateUnitUseCase,
    ListUnitsUseCase,
    RenameUnitUseCase,
    DeleteUnitUseCase,
  ],
  exports: [UnitRepository],
})
export class UnitsModule {}
