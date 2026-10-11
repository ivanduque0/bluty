import { Module } from '@nestjs/common';
import { CmsAuthModule } from '../cms-auth/cms-auth.module.js';
import { ContractsModule } from '../contracts/contracts.module.js';
import { PrismaService } from '../shared/infrastructure/prisma/prisma.service.js';
import { UnitsModule } from '../units/units.module.js';
import { MembershipRepository } from './application/ports/membership.repository.js';
import { MembershipsUnitOfWork } from './application/ports/memberships-unit-of-work.js';
import {
  AddMemberUseCase,
  ListMembersUseCase,
  ReactivateMemberUseCase,
  RemoveMemberUseCase,
  SuspendMemberUseCase,
  UpdateMemberUseCase,
} from './application/use-cases/member.use-cases.js';
import { MembersController } from './http/members.controller.js';
import { PrismaMembershipRepository } from './infrastructure/prisma-membership.repository.js';
import { PrismaMembershipsUnitOfWork } from './infrastructure/prisma-memberships-unit-of-work.js';

/**
 * App users and their memberships in units (role + schedule), managed from the CMS.
 * Depends on contracts (member limits) and units.
 */
@Module({
  imports: [CmsAuthModule, ContractsModule, UnitsModule],
  controllers: [MembersController],
  providers: [
    // Ports → adapters
    { provide: MembershipsUnitOfWork, useClass: PrismaMembershipsUnitOfWork },
    {
      provide: MembershipRepository,
      useFactory: (prisma: PrismaService) =>
        new PrismaMembershipRepository(prisma),
      inject: [PrismaService],
    },
    // Application
    AddMemberUseCase,
    ListMembersUseCase,
    UpdateMemberUseCase,
    SuspendMemberUseCase,
    ReactivateMemberUseCase,
    RemoveMemberUseCase,
  ],
  exports: [MembershipRepository],
})
export class MembershipsModule {}
