import { Module } from '@nestjs/common';
import { CmsAuthModule } from '../cms-auth/cms-auth.module.js';
import { PrismaService } from '../shared/infrastructure/prisma/prisma.service.js';
import { CmsUserRepository } from './application/ports/cms-user.repository.js';
import { CmsUsersUnitOfWork } from './application/ports/cms-users-unit-of-work.js';
import {
  ChangeOwnPasswordUseCase,
  ResetCmsUserPasswordUseCase,
} from './application/use-cases/cms-user-password.use-cases.js';
import { CreateCmsUserUseCase } from './application/use-cases/create-cms-user.use-case.js';
import { CreateSuperAdminUseCase } from './application/use-cases/create-super-admin.use-case.js';
import { DeleteCmsUserUseCase } from './application/use-cases/delete-cms-user.use-case.js';
import { ListCmsUsersUseCase } from './application/use-cases/list-cms-users.use-case.js';
import { CmsUsersController } from './http/cms-users.controller.js';
import { PrismaCmsUsersUnitOfWork } from './infrastructure/prisma-cms-users-unit-of-work.js';
import { PrismaCmsUserRepository } from './infrastructure/prisma-cms-user.repository.js';

/**
 * CMS user accounts and their passwords. Depends on cms-auth for guards, roles, password
 * hashing, and revoking and starting sessions.
 */
@Module({
  imports: [CmsAuthModule],
  controllers: [CmsUsersController],
  providers: [
    // Ports → adapters
    { provide: CmsUsersUnitOfWork, useClass: PrismaCmsUsersUnitOfWork },
    {
      provide: CmsUserRepository,
      useFactory: (prisma: PrismaService) =>
        new PrismaCmsUserRepository(prisma),
      inject: [PrismaService],
    },
    // Application
    ListCmsUsersUseCase,
    CreateCmsUserUseCase,
    DeleteCmsUserUseCase,
    CreateSuperAdminUseCase,
    ChangeOwnPasswordUseCase,
    ResetCmsUserPasswordUseCase,
  ],
  exports: [CreateSuperAdminUseCase],
})
export class CmsUsersModule {}
