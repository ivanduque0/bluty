import { Module } from '@nestjs/common';
import { AppAuthModule } from '../app-auth/app-auth.module.js';
import { CmsAuthModule } from '../cms-auth/cms-auth.module.js';
import { ContractsModule } from '../contracts/contracts.module.js';
import { PrismaService } from '../shared/infrastructure/prisma/prisma.service.js';
import { UnitsModule } from '../units/units.module.js';
import { AppUserRepository } from './application/ports/app-user.repository.js';
import { MembershipRepository } from './application/ports/membership.repository.js';
import { MembershipsUnitOfWork } from './application/ports/memberships-unit-of-work.js';
import {
  AddMemberUseCase,
  ListMembersUseCase,
  LookupMemberPhoneUseCase,
  ReactivateMemberUseCase,
  RemoveMemberUseCase,
  SuspendMemberUseCase,
  UpdateMemberUseCase,
} from './application/use-cases/member.use-cases.js';
import { ResolveActingPrimaryUseCase } from './application/use-cases/resolve-acting-primary.use-case.js';
import { AppMembersController } from './http/app-members.controller.js';
import { MembersController } from './http/members.controller.js';
import { PrismaAppUserRepository } from './infrastructure/prisma-app-user.repository.js';
import { PrismaMembershipRepository } from './infrastructure/prisma-membership.repository.js';
import { PrismaMembershipsUnitOfWork } from './infrastructure/prisma-memberships-unit-of-work.js';
import { AppUserDirectory } from './application/ports/app-user-directory.js';
import { ListAppUsersUseCase } from './application/use-cases/list-app-users.use-case.js';
import { AppUsersController } from './http/app-users.controller.js';
import { PrismaAppUserDirectory } from './infrastructure/prisma-app-user-directory.js';

/**
 * App users and their memberships in units (role + schedule), managed from the CMS and,
 * by primary members, from the app. Depends on contracts (member limits) and units.
 */
@Module({
  imports: [CmsAuthModule, AppAuthModule, ContractsModule, UnitsModule],
  controllers: [MembersController, AppMembersController, AppUsersController],
  providers: [
    // Ports → adapters
    { provide: MembershipsUnitOfWork, useClass: PrismaMembershipsUnitOfWork },
    {
      provide: MembershipRepository,
      useFactory: (prisma: PrismaService) =>
        new PrismaMembershipRepository(prisma),
      inject: [PrismaService],
    },
    {
      provide: AppUserDirectory,
      useFactory: (prisma: PrismaService) => new PrismaAppUserDirectory(prisma),
      inject: [PrismaService],
    },
    {
      provide: AppUserRepository,
      useFactory: (prisma: PrismaService) =>
        new PrismaAppUserRepository(prisma),
      inject: [PrismaService],
    },
    // Application
    AddMemberUseCase,
    ListMembersUseCase,
    UpdateMemberUseCase,
    SuspendMemberUseCase,
    ReactivateMemberUseCase,
    RemoveMemberUseCase,
    LookupMemberPhoneUseCase,
    ResolveActingPrimaryUseCase,
    ListAppUsersUseCase,
  ],
  exports: [MembershipRepository, ResolveActingPrimaryUseCase],
})
export class MembershipsModule {}
