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
  CreateActuatorUseCase,
  DeleteActuatorUseCase,
  GetActuatorProvisioningUseCase,
  ListActuatorsUseCase,
  UpdateActuatorUseCase,
} from '../application/use-cases/actuator.use-cases.js';
import { DevicesErrorFilter } from './devices-error.filter.js';
import {
  ActuatorProvisioningDto,
  ActuatorResponseDto,
  CreateActuatorDto,
  UpdateActuatorDto,
} from './dto/actuator.dto.js';
import { ProvisioningRequestDto } from './dto/controller-device.dto.js';

const uuid = () => new ParseUUIDPipe();

/**
 * ESP-01 actuators of a contract: one per gate, each driving the gate's relay. Super
 * admins only: a wrong change here stops gates from opening.
 */
@ApiTags('Actuators')
@ApiBearerAuth(CMS_BEARER_AUTH)
@ApiUnauthorizedResponse({ description: 'Missing or invalid access token' })
@ApiForbiddenResponse({
  description:
    'Only super admins manage devices; technicians only read what a board needs',
})
@ApiNotFoundResponse({
  type: DomainErrorResponseDto,
  description:
    'CONTRACT_NOT_FOUND, GATE_NOT_FOUND, ACTUATOR_NOT_FOUND or NETWORK_NOT_FOUND',
})
@Controller('cms/contracts/:contractId/actuators')
@UseGuards(CmsJwtGuard, CmsRolesGuard)
@CmsRoles('super_admin')
@UseFilters(DevicesErrorFilter)
export class ActuatorsController {
  constructor(
    private readonly createActuator: CreateActuatorUseCase,
    private readonly listActuators: ListActuatorsUseCase,
    private readonly updateActuator: UpdateActuatorUseCase,
    private readonly deleteActuator: DeleteActuatorUseCase,
    private readonly getProvisioning: GetActuatorProvisioningUseCase,
  ) {}

  /** Install an actuator on a gate, optionally on a device network. Audited. */
  @Post()
  @ApiBadRequestResponse({
    type: DomainErrorResponseDto,
    description: 'Invalid body or IP_OUTSIDE_NETWORK',
  })
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'GATE_ALREADY_HAS_ACTUATOR or IP_ADDRESS_TAKEN',
  })
  async create(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Body() body: CreateActuatorDto,
  ): Promise<ActuatorResponseDto> {
    return ActuatorResponseDto.from(
      await this.createActuator.execute(actor, contractId, body),
    );
  }

  /** List a contract's actuators, ordered by IP address. */
  @Get()
  @CmsRoles('super_admin', 'technician')
  async list(
    @Param('contractId', uuid()) contractId: string,
  ): Promise<ActuatorResponseDto[]> {
    return (await this.listActuators.execute(contractId)).map(
      ActuatorResponseDto.from,
    );
  }

  /**
   * Change the IP address or the device network. To move an actuator to another gate,
   * delete it and add a new one. Audited with before/after.
   */
  @Patch(':actuatorId')
  @ApiBadRequestResponse({
    type: DomainErrorResponseDto,
    description: 'Invalid body or IP_OUTSIDE_NETWORK',
  })
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'IP_ADDRESS_TAKEN or DEVICE_LINKED_IN_NETWORK',
  })
  async update(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('actuatorId', uuid()) actuatorId: string,
    @Body() body: UpdateActuatorDto,
  ): Promise<ActuatorResponseDto> {
    return ActuatorResponseDto.from(
      await this.updateActuator.execute(actor, contractId, actuatorId, {
        ...body,
      }),
    );
  }

  /**
   * Its IP, network and the keys of the controllers that drive it, to provision or replace
   * the ESP-01 without rotating anything (ADR-0014). Confirms the caller's password and is
   * rate-limited per user. Audited, without secrets.
   */
  @Post(':actuatorId/provisioning')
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
    @Param('actuatorId', uuid()) actuatorId: string,
    @Body() body: ProvisioningRequestDto,
  ): Promise<ActuatorProvisioningDto> {
    return this.getProvisioning.execute(
      actor,
      contractId,
      actuatorId,
      body.currentPassword,
    );
  }

  /** Delete an actuator and its links; its gate can then be deleted. Audited. */
  @Delete(':actuatorId')
  @HttpCode(HttpStatus.NO_CONTENT)
  remove(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('actuatorId', uuid()) actuatorId: string,
  ): Promise<void> {
    return this.deleteActuator.execute(actor, contractId, actuatorId);
  }
}
