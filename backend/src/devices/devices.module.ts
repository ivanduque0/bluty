import { Module } from '@nestjs/common';
import { CmsAuthModule } from '../cms-auth/cms-auth.module.js';
import { ContractsModule } from '../contracts/contracts.module.js';
import { PrismaService } from '../shared/infrastructure/prisma/prisma.service.js';
import { ActuatorRepository } from './application/ports/actuator.repository.js';
import { ControllerDeviceRepository } from './application/ports/controller-device.repository.js';
import { ControllerStatusRepository } from './application/ports/controller-status.repository.js';
import { DeviceLinkRepository } from './application/ports/device-link.repository.js';
import { DeviceNetworkRepository } from './application/ports/device-network.repository.js';
import { DevicesUnitOfWork } from './application/ports/devices-unit-of-work.js';
import {
  CreateActuatorUseCase,
  DeleteActuatorUseCase,
  GetActuatorProvisioningUseCase,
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
  MarkSilentControllersOfflineUseCase,
  ReportControllerStatusUseCase,
} from './application/use-cases/controller-status.use-cases.js';
import {
  LinkActuatorUseCase,
  ListDeviceLinksUseCase,
  RotateDeviceLinkKeyUseCase,
  UnlinkActuatorUseCase,
} from './application/use-cases/device-link.use-cases.js';
import {
  CreateDeviceNetworkUseCase,
  DeleteDeviceNetworkUseCase,
  ListDeviceNetworksUseCase,
  UpdateDeviceNetworkUseCase,
  ViewDeviceNetworkPasswordUseCase,
} from './application/use-cases/device-network.use-cases.js';
import { ActuatorsController } from './http/actuators.controller.js';
import { ControllerDevicesController } from './http/controller-devices.controller.js';
import { DeviceNetworksController } from './http/device-networks.controller.js';
import { ControllerStatusMonitor } from './infrastructure/controller-status.monitor.js';
import { PrismaActuatorRepository } from './infrastructure/prisma-actuator.repository.js';
import { PrismaControllerStatusRepository } from './infrastructure/prisma-controller-status.repository.js';
import { PrismaControllerDeviceRepository } from './infrastructure/prisma-controller-device.repository.js';
import { PrismaDeviceLinkRepository } from './infrastructure/prisma-device-link.repository.js';
import { PrismaDeviceNetworkRepository } from './infrastructure/prisma-device-network.repository.js';
import { PrismaDevicesUnitOfWork } from './infrastructure/prisma-devices-unit-of-work.js';

/**
 * ESP32 controllers, ESP-01 actuators, the links between them and the Wi-Fi networks they
 * join, managed from the CMS (ADR-0006, ADR-0014), and the online controllers' status over
 * MQTT. Gates are used inside its transactions through the gates adapter.
 */
@Module({
  imports: [CmsAuthModule, ContractsModule],
  controllers: [
    ControllerDevicesController,
    ActuatorsController,
    DeviceNetworksController,
  ],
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
      provide: ControllerStatusRepository,
      useFactory: (prisma: PrismaService) =>
        new PrismaControllerStatusRepository(prisma),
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
    {
      provide: DeviceNetworkRepository,
      useFactory: (prisma: PrismaService) =>
        new PrismaDeviceNetworkRepository(prisma),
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
    GetActuatorProvisioningUseCase,
    LinkActuatorUseCase,
    ListDeviceLinksUseCase,
    RotateDeviceLinkKeyUseCase,
    UnlinkActuatorUseCase,
    CreateDeviceNetworkUseCase,
    ListDeviceNetworksUseCase,
    UpdateDeviceNetworkUseCase,
    DeleteDeviceNetworkUseCase,
    ViewDeviceNetworkPasswordUseCase,
    ReportControllerStatusUseCase,
    MarkSilentControllersOfflineUseCase,
    // MQTT
    ControllerStatusMonitor,
  ],
})
export class DevicesModule {}
