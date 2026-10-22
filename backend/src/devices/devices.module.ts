import { Module } from '@nestjs/common';
import { CmsAuthModule } from '../cms-auth/cms-auth.module.js';
import { ContractsModule } from '../contracts/contracts.module.js';
import { PrismaService } from '../shared/infrastructure/prisma/prisma.service.js';
import { ActuatorRepository } from './application/ports/actuator.repository.js';
import { ControllerDeviceRepository } from './application/ports/controller-device.repository.js';
import { DeviceLinkRepository } from './application/ports/device-link.repository.js';
import { DevicesUnitOfWork } from './application/ports/devices-unit-of-work.js';
import {
  CreateActuatorUseCase,
  DeleteActuatorUseCase,
  ListActuatorsUseCase,
  UpdateActuatorUseCase,
} from './application/use-cases/actuator.use-cases.js';
import {
  CreateControllerUseCase,
  DeleteControllerUseCase,
  GetControllerProvisioningUseCase,
  ListControllersUseCase,
  RotateControllerSecretUseCase,
  UpdateControllerUseCase,
} from './application/use-cases/controller-device.use-cases.js';
import {
  LinkActuatorUseCase,
  ListDeviceLinksUseCase,
  RotateDeviceLinkKeyUseCase,
  UnlinkActuatorUseCase,
} from './application/use-cases/device-link.use-cases.js';
import { ActuatorsController } from './http/actuators.controller.js';
import { ControllerDevicesController } from './http/controller-devices.controller.js';
import { PrismaActuatorRepository } from './infrastructure/prisma-actuator.repository.js';
import { PrismaControllerDeviceRepository } from './infrastructure/prisma-controller-device.repository.js';
import { PrismaDeviceLinkRepository } from './infrastructure/prisma-device-link.repository.js';
import { PrismaDevicesUnitOfWork } from './infrastructure/prisma-devices-unit-of-work.js';

/**
 * ESP32 controllers, ESP-01 actuators and the links between them, managed from the CMS
 * (ADR-0006). Gates are used inside its transactions through the gates adapter.
 */
@Module({
  imports: [CmsAuthModule, ContractsModule],
  controllers: [ControllerDevicesController, ActuatorsController],
  providers: [
    // Ports → adapters
    { provide: DevicesUnitOfWork, useClass: PrismaDevicesUnitOfWork },
    {
      provide: ControllerDeviceRepository,
      useFactory: (prisma: PrismaService) =>
        new PrismaControllerDeviceRepository(prisma),
      inject: [PrismaService],
    },
    {
      provide: ActuatorRepository,
      useFactory: (prisma: PrismaService) =>
        new PrismaActuatorRepository(prisma),
      inject: [PrismaService],
    },
    {
      provide: DeviceLinkRepository,
      useFactory: (prisma: PrismaService) =>
        new PrismaDeviceLinkRepository(prisma),
      inject: [PrismaService],
    },
    // Application
    CreateControllerUseCase,
    ListControllersUseCase,
    UpdateControllerUseCase,
    RotateControllerSecretUseCase,
    GetControllerProvisioningUseCase,
    DeleteControllerUseCase,
    CreateActuatorUseCase,
    ListActuatorsUseCase,
    UpdateActuatorUseCase,
    DeleteActuatorUseCase,
    LinkActuatorUseCase,
    ListDeviceLinksUseCase,
    RotateDeviceLinkKeyUseCase,
    UnlinkActuatorUseCase,
  ],
})
export class DevicesModule {}
