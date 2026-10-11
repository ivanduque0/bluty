import {
  Body,
  Controller,
  Delete,
  Get,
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
  ApiBearerAuth,
  ApiConflictResponse,
  ApiNotFoundResponse,
  ApiTags,
  ApiForbiddenResponse,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import type { CmsPrincipal } from '../../cms-auth/application/ports/access-token-issuer.js';
import { CmsJwtGuard } from '../../cms-auth/http/cms-jwt.guard.js';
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
  ListActuatorsUseCase,
  UpdateActuatorUseCase,
} from '../application/use-cases/actuator.use-cases.js';
import { DevicesErrorFilter } from './devices-error.filter.js';
import {
  ActuatorResponseDto,
  CreateActuatorDto,
  UpdateActuatorDto,
} from './dto/actuator.dto.js';

const uuid = () => new ParseUUIDPipe();

/**
 * ESP-01 actuators of a contract: one per gate, each driving the gate's relay. Super
 * admins only: a wrong change here stops gates from opening.
 */
@ApiTags('Actuators')
@ApiBearerAuth(CMS_BEARER_AUTH)
@ApiUnauthorizedResponse({ description: 'Missing or invalid access token' })
@ApiForbiddenResponse({ description: 'Only super admins manage devices' })
@ApiNotFoundResponse({
  type: DomainErrorResponseDto,
  description: 'CONTRACT_NOT_FOUND, GATE_NOT_FOUND or ACTUATOR_NOT_FOUND',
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
  ) {}

  /** Install an actuator on a gate. Audited. */
  @Post()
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
  async list(
    @Param('contractId', uuid()) contractId: string,
  ): Promise<ActuatorResponseDto[]> {
    return (await this.listActuators.execute(contractId)).map(
      ActuatorResponseDto.from,
    );
  }

  /**
   * Change the IP address. To move an actuator to another gate, delete it and add a new
   * one. Audited with before/after.
   */
  @Patch(':actuatorId')
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'IP_ADDRESS_TAKEN',
  })
  async update(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', uuid()) contractId: string,
    @Param('actuatorId', uuid()) actuatorId: string,
    @Body() body: UpdateActuatorDto,
  ): Promise<ActuatorResponseDto> {
    return ActuatorResponseDto.from(
      await this.updateActuator.execute(
        actor,
        contractId,
        actuatorId,
        body.ipAddress,
      ),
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
