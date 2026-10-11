import { Module } from '@nestjs/common';
import { AppAuthModule } from '../app-auth/app-auth.module.js';
import { RestrictionsModule } from '../restrictions/restrictions.module.js';
import { PrismaService } from '../shared/infrastructure/prisma/prisma.service.js';
import { SyncReadModel } from './application/ports/sync-read-model.js';
import { GetSyncDataUseCase } from './application/use-cases/get-sync-data.use-case.js';
import { AppSyncController } from './http/app-sync.controller.js';
import { PrismaSyncReadModel } from './infrastructure/prisma-sync-read-model.js';

/** What the app downloads to open gates over BLE without internet. */
@Module({
  imports: [AppAuthModule, RestrictionsModule],
  controllers: [AppSyncController],
  providers: [
    // Ports → adapters
    {
      provide: SyncReadModel,
      useFactory: (prisma: PrismaService) => new PrismaSyncReadModel(prisma),
      inject: [PrismaService],
    },
    // Application
    GetSyncDataUseCase,
  ],
})
export class AppSyncModule {}
