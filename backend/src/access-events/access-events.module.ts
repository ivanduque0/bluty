import { Module } from '@nestjs/common';
import { AppAuthModule } from '../app-auth/app-auth.module.js';
import { CmsAuthModule } from '../cms-auth/cms-auth.module.js';
import { ContractsModule } from '../contracts/contracts.module.js';
import { MembershipsModule } from '../memberships/memberships.module.js';
import { PrismaService } from '../shared/infrastructure/prisma/prisma.service.js';
import { AccessEventRepository } from './application/ports/access-event.repository.js';
import {
  ListContractEventsUseCase,
  ListMyEventsUseCase,
  ListUnitEventsUseCase,
} from './application/use-cases/list-events.use-cases.js';
import { ReportAppEventsUseCase } from './application/use-cases/report-app-events.use-case.js';
import { AppEventsController } from './http/app-events.controller.js';
import { AppUnitEventsController } from './http/app-unit-events.controller.js';
import { CmsEventsController } from './http/cms-events.controller.js';
import { PrismaAccessEventRepository } from './infrastructure/prisma-access-event.repository.js';

/**
 * The access log: attempts reported by the app (and, later, by controllers over MQTT),
 * each stored exactly once (ADR-0003). Exports the repository for remote opening.
 */
@Module({
  imports: [AppAuthModule, CmsAuthModule, ContractsModule, MembershipsModule],
  controllers: [
    AppEventsController,
    AppUnitEventsController,
    CmsEventsController,
  ],
  providers: [
    // Ports → adapters
    {
      provide: AccessEventRepository,
      useFactory: (prisma: PrismaService) =>
        new PrismaAccessEventRepository(prisma),
      inject: [PrismaService],
    },
    // Application
    ReportAppEventsUseCase,
    ListContractEventsUseCase,
    ListMyEventsUseCase,
    ListUnitEventsUseCase,
  ],
  exports: [AccessEventRepository],
})
export class AccessEventsModule {}
