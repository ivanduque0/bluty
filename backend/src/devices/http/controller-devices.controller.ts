import {
  Body,
  Controller,
  Delete,
  Get,
  Header,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  UseFilters,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiConflictResponse,
  ApiNotFoundResponse,
  ApiTags,
  ApiForbiddenResponse,
  ApiTooManyRequestsResponse,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import { Throttle, ThrottlerGuard } from '@nestjs/throttler';
import type { CmsPrincipal } from '../../cms-auth/application/ports/access-token-issuer.js';
import { CmsJwtGuard } from '../../cms-auth/http/cms-jwt.guard.js';
import { byCmsUser, perMinute } from '../../cms-auth/http/cms-rate-limits.js';
import {
  CmsRoles,
  CmsRolesGuard,
} from '../../cms-auth/http/cms-roles.guard.js';
import { CurrentCmsPrincipal } from '../../cms-auth/http/current-cms-principal.decorator.js';
import { DomainErrorResponseDto } from '../../shared/http/dto/error-response.dto.js';
import { CMS_BEARER_AUTH } from '../../shared/http/openapi.js';
import {
  CreateControllerUseCase,
  DeleteControllerUseCase,
  GetControllerProvisioningUseCase,
  ListControllersUseCase,
  RotateControllerSecretUseCase,
  UpdateControllerUseCase,
} from '../application/use-cases/controller-device.use-cases.js';
import {
  LinkActuatorUseCase,
  ListDeviceLinksUseCase,
  RotateDeviceLinkKeyUseCase,
  UnlinkActuatorUseCase,
} from '../application/use-cases/device-link.use-cases.js';
import { DevicesErrorFilter } from './devices-error.filter.js';
import {
  ControllerResponseDto,
  ControllerWithSecretDto,
  CreateControllerDto,
  DeviceLinkDto,
  DeviceLinkWithKeyDto,
  LocalKeyDto,
  ProvisioningDto,
  ProvisioningRequestDto,
  SecretDto,
  UpdateControllerDto,
} from './dto/controller-device.dto.js';

const uuid = () => new ParseUUIDPipe();

/**
 * ESP32 controllers of a contract and the actuators each one may drive. Secrets and keys
 * are returned when generated, and a controller's secret again only through provisioning,
 * with the caller's password (ADR-0013); responses that carry them are marked
 * `Cache-Control: no-store` so no proxy or browser cache keeps them. Super admins only:
 * a wrong change here stops gates from opening. Technicians read what a board needs.
 */
@ApiTags('Controllers')
@ApiBearerAuth(CMS_BEARER_AUTH)
@ApiUnauthorizedResponse({ description: 'Missing or invalid access token' })
@ApiForbiddenResponse({
  description:
    'Only super admins manage devices; technicians only read what a board needs',
})
@ApiNotFoundResponse({
  type: DomainErrorResponseDto,
  description:
    'CONTRACT_NOT_FOUND, CONTROLLER_NOT_FOUND, ACTUATOR_NOT_FOUND, DEVICE_LINK_NOT_FOUND or NETWORK_NOT_FOUND',
})
@Controller('cms/contracts/:contractId/controllers')
@UseGuards(CmsJwtGuard, CmsRolesGuard)
@CmsRoles('super_admin')
@UseFilters(DevicesErrorFilter)
export class ControllerDevicesController {
  constructor(
    private readonly createController: CreateControllerUseCase,
    private readonly listControllers: ListControllersUseCase,
    private readonly updateController: UpdateControllerUseCase,
    private readonly rotateSecret: RotateControllerSecretUseCase,
    private readonly getProvisioning: GetControllerProvisioningUseCase,
    private readonly deleteController: DeleteControllerUseCase,
    private readonly linkActuator: LinkActuatorUseCase,
    private readonly listLinks: ListDeviceLinksUseCase,
    private readonly rotateLinkKey: RotateDeviceLinkKeyUseCase,
    private readonly unlinkActuator: UnlinkActuatorUseCase,
  ) {}

  /**
   * Register a controller, optionally on a device network. Returns its generated secret;
   * later only through provisioning data. Audited.
   */
  @Post()
  @Header('Cache-Control', 'no-store')
  @ApiBadRequestResponse({
    type: DomainErrorResponseDto,
    description: 'Invalid body or IP_OUTSIDE_NETWORK',
  })
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'CONTROLLER_NAME_TAKEN or IP_ADDRESS_TAKEN',
  })
  async create(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Body() body: CreateControllerDto,
  ): Promise<ControllerWithSecretDto> {
    const { controller, secret } = await this.createController.execute(
      actor,
      contractId,
      { ...body, description: body.description ?? null },
    );
    return { ...ControllerResponseDto.from(controller), secret };
  }

  /** List a contract's controllers, ordered by name. */
  @Get()
  @CmsRoles('super_admin', 'technician')
  async list(
    @Param('contractId', uuid()) contractId: string,
  ): Promise<ControllerResponseDto[]> {
    return (await this.listControllers.execute(contractId)).map(
      ControllerResponseDto.from,
    );
  }

  /**
   * Change name, description, IP address, device network or connectivity. Audited with
   * before/after.
   */
  @Patch(':controllerId')
  @ApiBadRequestResponse({
    type: DomainErrorResponseDto,
    description: 'Invalid body or IP_OUTSIDE_NETWORK',
  })
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description:
      'CONTROLLER_NAME_TAKEN, IP_ADDRESS_TAKEN or DEVICE_LINKED_IN_NETWORK',
  })
  async update(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('controllerId', uuid()) controllerId: string,
    @Body() body: UpdateControllerDto,
  ): Promise<ControllerResponseDto> {
    return ControllerResponseDto.from(
      await this.updateController.execute(actor, contractId, controllerId, {
        ...body,
      }),
    );
  }

  /**
   * Generate a new secret, e.g. after removing a member who had it on their phone. The old
   * one stops working once the device is provisioned with the new one. Audited.
   */
  @Post(':controllerId/rotate-secret')
  @HttpCode(HttpStatus.OK)
  @Header('Cache-Control', 'no-store')
  async rotate(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('controllerId', uuid()) controllerId: string,
  ): Promise<SecretDto> {
    return {
      secret: await this.rotateSecret.execute(actor, contractId, controllerId),
    };
  }

  /**
   * The current secret, gates, IP, network and linked actuators' keys, to provision or
   * replace the ESP32 without rotating anything, so no phone has to sync again (ADR-0013,
   * ADR-0014). Confirms the caller's password and is rate-limited per user like logging
   * in. Audited, without secrets.
   */
  @Post(':controllerId/provisioning')
  @CmsRoles('super_admin', 'technician')
  @HttpCode(HttpStatus.OK)
  @Header('Cache-Control', 'no-store')
  @UseGuards(ThrottlerGuard)
  @Throttle(perMinute(byCmsUser))
  @ApiBadRequestResponse({
    type: DomainErrorResponseDto,
    description: 'Invalid body or WRONG_CURRENT_PASSWORD',
  })
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'DEVICE_WITHOUT_NETWORK',
  })
  @ApiTooManyRequestsResponse({ description: 'Rate limit exceeded' })
  provisioning(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('controllerId', uuid()) controllerId: string,
    @Body() body: ProvisioningRequestDto,
  ): Promise<ProvisioningDto> {
    return this.getProvisioning.execute(
      actor,
      contractId,
      controllerId,
      body.currentPassword,
    );
  }

  /** Delete a controller and its links to actuators. Audited. */
  @Delete(':controllerId')
  @HttpCode(HttpStatus.NO_CONTENT)
  remove(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('controllerId', uuid()) controllerId: string,
  ): Promise<void> {
    return this.deleteController.execute(actor, contractId, controllerId);
  }

  /** Actuators this controller may drive. */
  @Get(':controllerId/actuators')
  @CmsRoles('super_admin', 'technician')
  async links(
    @Param('contractId', uuid()) contractId: string,
    @Param('controllerId', uuid()) controllerId: string,
  ): Promise<DeviceLinkDto[]> {
    return (await this.listLinks.execute(contractId, controllerId)).map(
      DeviceLinkDto.from,
    );
  }

  /**
   * Allow this controller to drive an actuator on its own network. Returns the pair's
   * generated key; later only through provisioning data. Audited.
   */
  @Post(':controllerId/actuators/:actuatorId')
  @Header('Cache-Control', 'no-store')
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description:
      'DEVICE_LINK_EXISTS, DIFFERENT_NETWORK or DEVICE_WITHOUT_NETWORK',
  })
  async link(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('controllerId', uuid()) controllerId: string,
    @Param('actuatorId', uuid()) actuatorId: string,
  ): Promise<DeviceLinkWithKeyDto> {
    const { link, localKey } = await this.linkActuator.execute(
      actor,
      contractId,
      controllerId,
      actuatorId,
    );
    return { ...DeviceLinkDto.from(link), localKey };
  }

  /** Generate a new key for the pair, e.g. after replacing one of the devices. Audited. */
  @Post(':controllerId/actuators/:actuatorId/rotate-key')
  @HttpCode(HttpStatus.OK)
  @Header('Cache-Control', 'no-store')
  async rotateKey(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('controllerId', uuid()) controllerId: string,
    @Param('actuatorId', uuid()) actuatorId: string,
  ): Promise<LocalKeyDto> {
    return {
      localKey: await this.rotateLinkKey.execute(
        actor,
        contractId,
        controllerId,
        actuatorId,
      ),
    };
  }

  /** Stop this controller from driving the actuator. Audited. */
  @Delete(':controllerId/actuators/:actuatorId')
  @HttpCode(HttpStatus.NO_CONTENT)
  unlink(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('controllerId', uuid()) controllerId: string,
    @Param('actuatorId', uuid()) actuatorId: string,
  ): Promise<void> {
    return this.unlinkActuator.execute(
      actor,
      contractId,
      controllerId,
      actuatorId,
    );
  }
}
