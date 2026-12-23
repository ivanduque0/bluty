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
  CreateGateUseCase,
  DeleteGateUseCase,
  ListGatesUseCase,
  UpdateGateUseCase,
} from '../application/use-cases/gate.use-cases.js';
import { GatesErrorFilter } from './gates-error.filter.js';
import { GateInputDto, GateResponseDto } from './dto/gate.dto.js';

@ApiTags('Gates')
@ApiBearerAuth(CMS_BEARER_AUTH)
@ApiUnauthorizedResponse({ description: 'Missing or invalid access token' })
@ApiNotFoundResponse({
  type: DomainErrorResponseDto,
  description: 'CONTRACT_NOT_FOUND or GATE_NOT_FOUND',
})
@Controller('cms/contracts/:contractId/gates')
@UseGuards(CmsJwtGuard, CmsRolesGuard)
@UseFilters(GatesErrorFilter)
export class GatesController {
  constructor(
    private readonly createGate: CreateGateUseCase,
    private readonly listGates: ListGatesUseCase,
    private readonly updateGate: UpdateGateUseCase,
    private readonly deleteGate: DeleteGateUseCase,
  ) {}

  /** Add a gate to a contract. Every member can use it unless restricted. Audited. */
  @Post()
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'GATE_NAME_TAKEN',
  })
  async create(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
    @Body() body: GateInputDto,
  ): Promise<GateResponseDto> {
    return GateResponseDto.from(
      await this.createGate.execute(actor, contractId, body.name, body.type),
    );
  }

  /** List a contract's active gates, ordered by name. */
  @Get()
  @CmsRoles('super_admin', 'staff', 'technician')
  async list(
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
  ): Promise<GateResponseDto[]> {
    return (await this.listGates.execute(contractId)).map(GateResponseDto.from);
  }

  /** Change a gate's name and, when sent, its type. Audited with before/after. */
  @Patch(':gateId')
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'GATE_NAME_TAKEN',
  })
  async update(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
    @Param('gateId', new ParseUUIDPipe()) gateId: string,
    @Body() body: GateInputDto,
  ): Promise<GateResponseDto> {
    return GateResponseDto.from(
      await this.updateGate.execute(
        actor,
        contractId,
        gateId,
        body.name,
        body.type,
      ),
    );
  }

  /**
   * Soft-delete a gate; its access events are kept. Audited. Fails with 409
   * GATE_HAS_ACTUATOR while an actuator is installed on it.
   */
  @Delete(':gateId')
  @ApiConflictResponse({
    type: DomainErrorResponseDto,
    description: 'GATE_HAS_ACTUATOR',
  })
  @HttpCode(HttpStatus.NO_CONTENT)
  remove(
    @CurrentCmsPrincipal() actor: CmsPrincipal,
    @Param('contractId', new ParseUUIDPipe()) contractId: string,
    @Param('gateId', new ParseUUIDPipe()) gateId: string,
  ): Promise<void> {
    return this.deleteGate.execute(actor, contractId, gateId);
  }
}
