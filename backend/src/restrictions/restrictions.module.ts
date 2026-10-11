import { Module } from '@nestjs/common';
import { AppAuthModule } from '../app-auth/app-auth.module.js';
import { CmsAuthModule } from '../cms-auth/cms-auth.module.js';
import { ContractsModule } from '../contracts/contracts.module.js';
import { GatesModule } from '../gates/gates.module.js';
import { MembershipsModule } from '../memberships/memberships.module.js';
import { PrismaService } from '../shared/infrastructure/prisma/prisma.service.js';
import { UnitsModule } from '../units/units.module.js';
import { RestrictionRepository } from './application/ports/restriction.repository.js';
import { RestrictionsUnitOfWork } from './application/ports/restrictions-unit-of-work.js';
import {
  GetMemberAccessUseCase,
  LiftGateRestrictionUseCase,
  LiftServiceRestrictionUseCase,
  ListRestrictionsUseCase,
  RestrictGateUseCase,
  RestrictServiceUseCase,
} from './application/use-cases/restriction.use-cases.js';
import { AppMemberRestrictionsController } from './http/app-member-restrictions.controller.js';
import { RestrictionsController } from './http/restrictions.controller.js';
import { PrismaRestrictionRepository } from './infrastructure/prisma-restriction.repository.js';
import { PrismaRestrictionsUnitOfWork } from './infrastructure/prisma-restrictions-unit-of-work.js';

/**
 * Gate and service restrictions at contract, unit and member level, managed from the
 * CMS (and at member level by primary members, from the app). Exports RestrictionRepository for access decisions.
 */
@Module({
  imports: [
    CmsAuthModule,
    AppAuthModule,
    ContractsModule,
    UnitsModule,
    GatesModule,
    MembershipsModule,
  ],
  controllers: [RestrictionsController, AppMemberRestrictionsController],
  providers: [
    // Ports → adapters
    { provide: RestrictionsUnitOfWork, useClass: PrismaRestrictionsUnitOfWork },
    {
      provide: RestrictionRepository,
      useFactory: (prisma: PrismaService) =>
        new PrismaRestrictionRepository(prisma),
      inject: [PrismaService],
    },
    // Application
    RestrictGateUseCase,
    LiftGateRestrictionUseCase,
    RestrictServiceUseCase,
    LiftServiceRestrictionUseCase,
    ListRestrictionsUseCase,
    GetMemberAccessUseCase,
  ],
  exports: [RestrictionRepository],
})
export class RestrictionsModule {}
